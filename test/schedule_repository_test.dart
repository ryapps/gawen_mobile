import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/network/api_failure.dart';
import 'package:frontend/modules/schedule/data/schedule_repository.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/my_schedule_entity.dart';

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

  test(
    'my schedules request inclusive date range and parses assignments',
    () async {
      RequestOptions? request;
      final repository = ScheduleRepository(
        client: _client((options) {
          request = options;
          return {
            'status': 'ok',
            'data': {
              'schedules': [_myScheduleJson()],
            },
          };
        }),
      );

      final result = await repository.getMySchedules(
        startDate: '2026-11-20',
        endDate: '2026-11-30',
      );

      expect(request?.path, '/api/me/schedules');
      expect(request?.queryParameters, {
        'startDate': '2026-11-20',
        'endDate': '2026-11-30',
      });
      expect(result.schedules, isA<List<MyScheduleEntity>>());
      expect(result.schedules.single.startTimeSnapshot, '20:00');
      expect(result.schedules.single.endTimeSnapshot, '04:00');
      expect(result.schedules.single.crossesMidnight, isTrue);
      expect(result.capacitySummaries, isEmpty);
    },
  );

  test('my schedules accepts empty collection', () async {
    final repository = ScheduleRepository(
      client: _client(
        (_) => {
          'status': 'ok',
          'data': {'schedules': <dynamic>[]},
        },
      ),
    );

    final result = await repository.getMySchedules(
      startDate: '2027-01-01',
      endDate: '2027-01-02',
    );

    expect(result.schedules, isEmpty);
  });

  test(
    'my schedule detail uses the employee endpoint and parses the entity',
    () async {
      RequestOptions? request;
      final scheduleJson = _myScheduleJson()
        ..['coworkers'] = [
          {
            'id': 'assignment-2',
            'employee': {
              'id': 'employee-2',
              'name': 'John Doe',
              'position': 'Kasir',
              'photoProfile': null,
            },
          },
        ];
      final repository = ScheduleRepository(
        client: _client((options) {
          request = options;
          return {
            'status': 'ok',
            'data': {'schedule': scheduleJson},
          };
        }),
      );

      final schedule = await repository.getMyScheduleDetail('assignment-1');

      expect(request?.path, '/api/me/schedules/assignment-1');
      expect(schedule.id, 'assignment-1');
      expect(schedule, isA<MyScheduleEntity>());
      expect(schedule.coworkers, hasLength(1));
      expect(schedule.coworkers.single.assignmentId, 'assignment-2');
      expect(schedule.coworkers.single.employee.name, 'John Doe');
      expect(schedule.coworkers.single.employee.position, 'Kasir');
      expect(schedule.coworkers.single.employee.photoProfile, isNull);
    },
  );

  test('my schedule detail forwards API failures through ApiFailure', () async {
    final client = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              response: Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 404,
                data: {'status': 'error', 'message': 'Jadwal tidak ditemukan.'},
              ),
            ),
          );
        },
      ),
    );
    final repository = ScheduleRepository(client: client);

    await expectLater(
      repository.getMyScheduleDetail('missing-assignment'),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          'Jadwal tidak ditemukan.',
        ),
      ),
    );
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

Map<String, dynamic> _myScheduleJson() => {
  'id': 'assignment-1',
  'organizationId': 'organization-1',
  'employeeId': 'employee-1',
  'shiftId': 'shift-1',
  'workDate': '2026-11-20',
  'startTime': '20:00',
  'endTime': '04:00',
  'startsAt': '2026-11-20T20:00:00.000Z',
  'endsAt': '2026-11-21T04:00:00.000Z',
  'status': 'PUBLISHED',
  'notes': null,
  'employee': {'id': 'employee-1', 'name': 'Ayu'},
  'shift': {
    'id': 'shift-1',
    'name': 'Shift Template',
    'startTime': '18:00',
    'endTime': '02:00',
    'capacity': 2,
    'isActive': false,
  },
  'createdAt': '2026-11-01T10:00:00.000Z',
  'updatedAt': '2026-11-02T10:00:00.000Z',
};
