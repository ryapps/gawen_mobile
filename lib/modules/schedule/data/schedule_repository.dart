import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_failure.dart';
import '../domain/entities/my_schedule_entity.dart';
import '../domain/entities/schedule_employee_entity.dart';
import '../domain/entities/schedule_entity.dart';
import '../domain/repositories/my_schedule_repository.dart';
import 'models/my_schedule_model.dart';
import 'models/schedule_model.dart';
import 'models/schedule_employee_model.dart';

class ScheduleRepository implements MyScheduleRepository {
  ScheduleRepository({Dio? client}) : _client = client ?? ApiClient.dio;

  final Dio _client;

  Future<
    ({
      List<ScheduleEntity> schedules,
      SchedulePagination pagination,
      List<ScheduleCapacitySummary> capacitySummaries,
    })
  >
  getSchedules({
    required String startDate,
    required String endDate,
    String? employeeId,
    String? shiftId,
    int page = 1,
    int limit = 20,
  }) => executeApiRequest(() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/schedules',
      queryParameters: {
        'startDate': startDate,
        'endDate': endDate,
        if (employeeId != null && employeeId.trim().isNotEmpty)
          'employeeId': employeeId.trim(),
        if (shiftId != null && shiftId.trim().isNotEmpty)
          'shiftId': shiftId.trim(),
        'page': page,
        'limit': limit,
      },
    );
    final data = _data(response, 'Respons daftar jadwal tidak valid.');
    final schedules = _scheduleList(
      data['schedules'],
      'Data jadwal tidak valid.',
    );
    final summaries = _summaryList(data['capacitySummaries']);
    final pagination = data['pagination'];
    if (pagination is! Map<String, dynamic>) {
      throw const ApiFailure('Pagination jadwal tidak valid.');
    }
    return (
      schedules: schedules,
      pagination: _pagination(pagination),
      capacitySummaries: summaries,
    );
  });

  Future<ScheduleEntity> getSchedule(String assignmentId) =>
      executeApiRequest(() async {
        final response = await _client.get<Map<String, dynamic>>(
          '/api/schedules/$assignmentId',
        );
        final data = _data(response, 'Respons detail jadwal tidak valid.');
        return _schedule(data['schedule'], 'Data detail jadwal tidak valid.');
      });

  Future<ScheduleEntity> createSchedule({
    required String employeeId,
    required String shiftId,
    required String workDate,
    required ScheduleStatus status,
    String? notes,
  }) => executeApiRequest(() async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/schedules',
      data: {
        'employeeId': employeeId,
        'shiftId': shiftId,
        'workDate': workDate,
        'status': _statusToApi(status),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    final data = _data(response, 'Respons pembuatan jadwal tidak valid.');
    return _schedule(data['schedule'], 'Data jadwal tidak valid.');
  });

  Future<List<ScheduleEntity>> createBulkSchedules({
    required List<String> employeeIds,
    required String shiftId,
    required String workDate,
    required ScheduleStatus status,
    String? notes,
  }) => executeApiRequest(() async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/schedules/bulk',
      data: {
        'employeeIds': employeeIds,
        'shiftId': shiftId,
        'workDate': workDate,
        'status': _statusToApi(status),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    final data = _data(response, 'Respons pembuatan jadwal tidak valid.');
    return _scheduleList(data['schedules'], 'Data jadwal tidak valid.');
  });

  Future<ScheduleEntity> updateSchedule({
    required String assignmentId,
    String? employeeId,
    String? shiftId,
    String? workDate,
    ScheduleStatus? status,
    String? notes,
    bool notesProvided = false,
  }) => executeApiRequest(() async {
    final fields = <String, dynamic>{
      ...?employeeId == null ? null : {'employeeId': employeeId},
      ...?shiftId == null ? null : {'shiftId': shiftId},
      ...?workDate == null ? null : {'workDate': workDate},
      ...?status == null ? null : {'status': _statusToApi(status)},
      if (notesProvided)
        'notes': notes?.trim().isNotEmpty == true ? notes!.trim() : null,
    };
    if (fields.isEmpty) {
      throw const ApiFailure('Minimal satu perubahan jadwal harus diberikan.');
    }
    final response = await _client.patch<Map<String, dynamic>>(
      '/api/schedules/$assignmentId',
      data: fields,
    );
    final data = _data(response, 'Respons perubahan jadwal tidak valid.');
    return _schedule(data['schedule'], 'Data jadwal tidak valid.');
  });

  Future<List<ScheduleEntity>> updateBulkSchedules({
    required List<String> assignmentIds,
    required List<String> employeeIds,
    required String shiftId,
    required String workDate,
    required ScheduleStatus status,
    String? notes,
  }) => executeApiRequest(() async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/api/schedules/bulk',
      data: {
        'assignmentIds': assignmentIds,
        'employeeIds': employeeIds,
        'shiftId': shiftId,
        'workDate': workDate,
        'status': _statusToApi(status),
        'notes': notes?.trim().isNotEmpty == true ? notes!.trim() : null,
      },
    );
    final data = _data(response, 'Respons perubahan jadwal tidak valid.');
    return _scheduleList(data['schedules'], 'Data jadwal tidak valid.');
  });

  Future<void> deleteSchedule(String assignmentId) =>
      executeApiRequest(() async {
        await _client.delete<void>('/api/schedules/$assignmentId');
      });

  Future<void> deleteBulkSchedules(List<String> assignmentIds) =>
      executeApiRequest(() async {
        await _client.delete<void>(
          '/api/schedules/bulk',
          data: {'assignmentIds': assignmentIds},
        );
      });

  Future<List<ScheduleEmployeeEntity>> getUnscheduledEmployees(
    String workDate,
  ) => executeApiRequest(() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/schedules/unscheduled',
      queryParameters: {'workDate': workDate},
    );
    final data = _data(
      response,
      'Respons employee belum terjadwal tidak valid.',
    );
    final employees = data['employees'];
    if (employees is! List ||
        employees.any((item) => item is! Map<String, dynamic>)) {
      throw const ApiFailure('Data employee belum terjadwal tidak valid.');
    }
    return employees
        .cast<Map<String, dynamic>>()
        .map(ScheduleEmployeeModel.fromJson)
        .toList(growable: false);
  });

  @override
  Future<MyScheduleCollection> getMySchedules({
    required String startDate,
    required String endDate,
  }) => executeApiRequest(() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/api/me/schedules',
      queryParameters: {'startDate': startDate, 'endDate': endDate},
    );
    final data = _data(response, 'Respons jadwal saya tidak valid.');
    return (
      schedules: _myScheduleList(
        data['schedules'],
        'Data jadwal saya tidak valid.',
      ),
      capacitySummaries: _summaryList(data['capacitySummaries']),
    );
  });

  @override
  Future<MyScheduleEntity> getMyScheduleDetail(String scheduleId) =>
      executeApiRequest(() async {
        final response = await _client.get<Map<String, dynamic>>(
          '/api/me/schedules/$scheduleId',
        );
        final data = _data(response, 'Respons detail jadwal saya tidak valid.');
        return _mySchedule(
          data['schedule'],
          'Data detail jadwal saya tidak valid.',
        );
      });

  Future<ScheduleEntity> getMySchedule(String assignmentId) =>
      getMyScheduleDetail(assignmentId);

  Map<String, dynamic> _data(
    Response<Map<String, dynamic>> response,
    String message,
  ) {
    final data = response.data?['data'];
    if (data is! Map<String, dynamic>) throw ApiFailure(message);
    return data;
  }

  ScheduleEntity _schedule(Object? value, String message) {
    if (value is! Map<String, dynamic>) throw ApiFailure(message);
    return ScheduleModel.fromJson(value);
  }

  List<ScheduleEntity> _scheduleList(Object? value, String message) {
    if (value is! List || value.any((item) => item is! Map<String, dynamic>)) {
      throw ApiFailure(message);
    }
    return value
        .cast<Map<String, dynamic>>()
        .map(ScheduleModel.fromJson)
        .toList(growable: false);
  }

  MyScheduleEntity _mySchedule(Object? value, String message) {
    if (value is! Map<String, dynamic>) throw ApiFailure(message);
    return MyScheduleModel.fromJson(value).toEntity();
  }

  List<MyScheduleEntity> _myScheduleList(Object? value, String message) {
    if (value is! List || value.any((item) => item is! Map<String, dynamic>)) {
      throw ApiFailure(message);
    }
    return value
        .cast<Map<String, dynamic>>()
        .map(MyScheduleModel.fromJson)
        .map((schedule) => schedule.toEntity())
        .toList(growable: false);
  }

  SchedulePagination _pagination(Map<String, dynamic> json) {
    final page = json['page'];
    final limit = json['limit'];
    final total = json['total'];
    final totalPages = json['totalPages'];
    if (page is! int ||
        limit is! int ||
        total is! int ||
        totalPages is! int ||
        page < 1 ||
        limit < 1 ||
        total < 0 ||
        totalPages < 0) {
      throw const ApiFailure('Pagination jadwal tidak valid.');
    }
    return SchedulePagination(
      page: page,
      limit: limit,
      total: total,
      totalPages: totalPages,
    );
  }

  List<ScheduleCapacitySummary> _summaryList(Object? value) {
    if (value == null) return const [];
    if (value is! List) {
      throw const ApiFailure('Ringkasan kapasitas jadwal tidak valid.');
    }
    return value
        .map(ScheduleCapacitySummaryModel.fromJson)
        .toList(growable: false);
  }

  String _statusToApi(ScheduleStatus status) => switch (status) {
    ScheduleStatus.draft => 'DRAFT',
    ScheduleStatus.published => 'PUBLISHED',
    ScheduleStatus.cancelled => 'CANCELLED',
  };
}
