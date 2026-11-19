import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/schedule/data/schedule_repository.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';

void main() {
  test(
    'schedule repository sends owner filters and parses pagination',
    () async {
      RequestOptions? request;
      final repository = ScheduleRepository(
        client: _client((options) {
          request = options;
          return {
            'status': 'ok',
            'data': {
              'schedules': [_scheduleJson()],
              'capacitySummaries': [
                {
                  'shiftId': 'shift-1',
                  'workDate': '2026-11-16',
                  'capacity': 3,
                  'filled': 1,
                  'remaining': 2,
                  'isFull': false,
                },
              ],
              'pagination': {
                'page': 2,
                'limit': 20,
                'total': 21,
                'totalPages': 2,
              },
            },
          };
        }),
      );

      final result = await repository.getSchedules(
        startDate: '2026-11-16',
        endDate: '2026-11-22',
        employeeId: 'employee-1',
        page: 2,
      );

      expect(request?.path, '/api/schedules');
      expect(request?.queryParameters['startDate'], '2026-11-16');
      expect(request?.queryParameters['employeeId'], 'employee-1');
      expect(result.schedules.single.id, 'assignment-1');
      expect(result.pagination.totalPages, 2);
      expect(result.capacitySummaries.single.remaining, 2);
    },
  );

  test('schedule repository only sends non-null update fields', () async {
    RequestOptions? request;
    final repository = ScheduleRepository(
      client: _client((options) {
        request = options;
        return {
          'status': 'ok',
          'data': {'schedule': _scheduleJson()},
        };
      }),
    );

    await repository.updateSchedule(
      assignmentId: 'assignment-1',
      shiftId: 'shift-2',
    );

    expect(request?.path, '/api/schedules/assignment-1');
    expect(request?.data, {'shiftId': 'shift-2'});
  });

  test('schedule repository sends optional note and selected status', () async {
    final requests = <RequestOptions>[];
    final repository = ScheduleRepository(
      client: _client((options) {
        requests.add(options);
        if (options.path.endsWith('/bulk')) {
          return {
            'status': 'ok',
            'data': {
              'schedules': [_scheduleJson()],
            },
          };
        }
        return {
          'status': 'ok',
          'data': {'schedule': _scheduleJson()},
        };
      }),
    );

    await repository.createSchedule(
      employeeId: 'employee-1',
      shiftId: 'shift-1',
      workDate: '2026-11-16',
      status: ScheduleStatus.published,
      notes: '  Catatan  ',
    );
    await repository.createBulkSchedules(
      employeeIds: const ['employee-1'],
      shiftId: 'shift-1',
      workDate: '2026-11-16',
      status: ScheduleStatus.draft,
      notes: 'Catatan bersama',
    );

    expect(requests[0].data['status'], 'PUBLISHED');
    expect(requests[0].data['notes'], 'Catatan');
    expect(requests[1].data['status'], 'DRAFT');
    expect(requests[1].data['notes'], 'Catatan bersama');
  });

  test('schedule repository can clear an assignment note', () async {
    RequestOptions? request;
    final repository = ScheduleRepository(
      client: _client((options) {
        request = options;
        return {
          'status': 'ok',
          'data': {'schedule': _scheduleJson()},
        };
      }),
    );

    await repository.updateSchedule(
      assignmentId: 'assignment-1',
      notesProvided: true,
    );

    expect(request?.data, {'notes': null});
  });

  test('schedule repository rejects an empty partial update', () async {
    final repository = ScheduleRepository(client: _client((_) => {}));

    await expectLater(
      repository.updateSchedule(assignmentId: 'assignment-1'),
      throwsA(isA<Exception>()),
    );
  });

  test('schedule repository parses unscheduled employees', () async {
    final repository = ScheduleRepository(
      client: _client(
        (_) => {
          'status': 'ok',
          'data': {
            'employees': [
              {
                'id': 'employee-1',
                'name': 'Ayu',
                'userId': 'user-1',
                'photoProfile': null,
              },
            ],
          },
        },
      ),
    );

    final employees = await repository.getUnscheduledEmployees('2026-11-16');

    expect(employees.single.id, 'employee-1');
    expect(employees.single.name, 'Ayu');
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

Map<String, dynamic> _scheduleJson() => {
  'id': 'assignment-1',
  'organizationId': 'organization-1',
  'employeeId': 'employee-1',
  'shiftId': 'shift-1',
  'workDate': '2026-11-16',
  'startTime': '08:00',
  'endTime': '16:00',
  'startsAt': '2026-11-16T08:00:00.000Z',
  'endsAt': '2026-11-16T16:00:00.000Z',
  'status': 'DRAFT',
  'notes': null,
  'employee': {'id': 'employee-1', 'name': 'Ayu'},
  'shift': {
    'id': 'shift-1',
    'organizationId': 'organization-1',
    'name': 'Shift Pagi',
    'startTime': '08:00',
    'endTime': '16:00',
    'isActive': true,
    'capacity': 3,
  },
};
