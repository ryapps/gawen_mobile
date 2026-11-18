import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/shift/data/shift_repository.dart';

void main() {
  test('shift repository sends capacity when creating a shift', () async {
    RequestOptions? request;
    final repository = ShiftRepository(
      client: _client((options) {
        request = options;
        return {
          'status': 'ok',
          'data': {'shift': _shiftJson()},
        };
      }),
    );

    await repository.createShift(
      organizationId: 'organization-1',
      name: 'Shift Pagi',
      startTime: '08:00',
      endTime: '16:00',
      capacity: 3,
    );

    expect(request?.data['capacity'], 3);
  });

  test('shift repository sends capacity when updating a shift', () async {
    RequestOptions? request;
    final repository = ShiftRepository(
      client: _client((options) {
        request = options;
        return {
          'status': 'ok',
          'data': {'shift': _shiftJson()},
        };
      }),
    );

    await repository.updateShift(
      organizationId: 'organization-1',
      shiftId: 'shift-1',
      capacity: 4,
    );

    expect(request?.data, {'capacity': 4});
  });
}

Dio _client(Map<String, dynamic> Function(RequestOptions) response) {
  final client = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  client.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.resolve(
          Response(
            requestOptions: options,
            statusCode: 200,
            data: response(options),
          ),
        );
      },
    ),
  );
  return client;
}

Map<String, dynamic> _shiftJson() => {
  'id': 'shift-1',
  'organizationId': 'organization-1',
  'name': 'Shift Pagi',
  'startTime': '08:00',
  'endTime': '16:00',
  'capacity': 3,
  'isActive': true,
};
