import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../domain/entities/shift_entity.dart';
import 'models/shift_model.dart';

class ShiftRepository {
  ShiftRepository({Dio? client}) : _client = client ?? ApiClient.dio;

  final Dio _client;

  Future<List<ShiftEntity>> getShifts({
    required String organizationId,
    bool activeOnly = false,
  }) => executeApiRequest(() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/organizations/$organizationId/shifts',
      queryParameters: activeOnly ? {'activeOnly': 'true'} : null,
    );
    final shifts = response.data?['data']?['shifts'];
    if (shifts is! List ||
        shifts.any((item) => item is! Map<String, dynamic>)) {
      throw const ApiFailure('Respons daftar shift tidak valid.');
    }
    return shifts
        .cast<Map<String, dynamic>>()
        .map(ShiftModel.fromJson)
        .toList(growable: false);
  });

  Future<ShiftEntity> createShift({
    required String organizationId,
    required String name,
    required String startTime,
    required String endTime,
    required int capacity,
  }) => executeApiRequest(() async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/organizations/$organizationId/shifts',
      data: {
        'name': name,
        'startTime': startTime,
        'endTime': endTime,
        'capacity': capacity,
      },
    );
    return _parseShift(response, 'Respons pembuatan shift tidak valid.');
  });

  Future<ShiftEntity> updateShift({
    required String organizationId,
    required String shiftId,
    String? name,
    String? startTime,
    String? endTime,
    bool? isActive,
    int? capacity,
  }) => executeApiRequest(() async {
    final fields = <String, dynamic>{
      ...?name == null ? null : {'name': name},
      ...?startTime == null ? null : {'startTime': startTime},
      ...?endTime == null ? null : {'endTime': endTime},
      ...?isActive == null ? null : {'isActive': isActive},
      ...?capacity == null ? null : {'capacity': capacity},
    };
    if (fields.isEmpty) {
      throw const ApiFailure('Minimal satu perubahan shift harus diberikan.');
    }
    final response = await _client.patch<Map<String, dynamic>>(
      '/api/organizations/$organizationId/shifts/$shiftId',
      data: fields,
    );
    return _parseShift(response, 'Respons perubahan shift tidak valid.');
  });

  Future<void> deleteShift({
    required String organizationId,
    required String shiftId,
  }) => executeApiRequest(() async {
    await _client.delete<void>(
      '/api/organizations/$organizationId/shifts/$shiftId',
    );
  });

  ShiftEntity _parseShift(
    Response<Map<String, dynamic>> response,
    String errorMessage,
  ) {
    final shift = response.data?['data']?['shift'];
    if (shift is! Map<String, dynamic>) {
      throw ApiFailure(errorMessage);
    }
    return ShiftModel.fromJson(shift);
  }
}
