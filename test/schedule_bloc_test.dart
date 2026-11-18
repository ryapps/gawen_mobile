import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/schedule/data/schedule_repository.dart';
import 'package:frontend/modules/schedule/presentation/bloc/schedule_bloc.dart';

void main() {
  test('schedule bloc starts with initial state', () {
    final bloc = ScheduleBloc(ScheduleRepository(client: _client((_) => {})));
    expect(bloc.state.loadStatus, ScheduleLoadStatus.initial);
    expect(bloc.state.operationStatus, ScheduleOperationStatus.idle);
    bloc.close();
  });

  test('schedule bloc loads schedules successfully', () async {
    final bloc = ScheduleBloc(
      ScheduleRepository(client: _client((_) => _response())),
    );
    final states = <ScheduleState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(
      const ScheduleLoadRequested(
        startDate: '2026-11-16',
        endDate: '2026-11-22',
      ),
    );
    await bloc.stream.firstWhere(
      (state) => state.loadStatus == ScheduleLoadStatus.loaded,
    );

    expect(states.last.schedules.single.id, 'assignment-1');
    await subscription.cancel();
    await bloc.close();
  });

  test('schedule bloc keeps loaded data when an operation fails', () async {
    var requestCount = 0;
    final bloc = ScheduleBloc(
      ScheduleRepository(
        client: _client((options) {
          requestCount++;
          if (options.path == '/api/schedules' && requestCount == 1) {
            return _response();
          }
          throw DioException(
            requestOptions: options,
            response: Response(
              requestOptions: options,
              statusCode: 403,
              data: {
                'status': 'error',
                'message': 'Anda tidak memiliki akses.',
              },
            ),
          );
        }),
      ),
    );

    bloc.add(
      const ScheduleLoadRequested(
        startDate: '2026-11-16',
        endDate: '2026-11-22',
      ),
    );
    await bloc.stream.firstWhere(
      (state) => state.loadStatus == ScheduleLoadStatus.loaded,
    );
    bloc.add(const ScheduleDeleteRequested('assignment-1'));
    final failure = await bloc.stream.firstWhere(
      (state) => state.operationStatus == ScheduleOperationStatus.failure,
    );

    expect(failure.schedules.single.id, 'assignment-1');
    expect(failure.operationMessage, isA<String>());
    await bloc.close();
  });

  test('schedule bloc reports successful employee assignment', () async {
    final bloc = ScheduleBloc(
      ScheduleRepository(
        client: _client((options) {
          if (options.method == 'POST') {
            return {
              'status': 'ok',
              'data': {'schedule': _scheduleJson()},
            };
          }
          return _response();
        }),
      ),
    );

    bloc.add(
      const EmployeeAssignmentRequested(
        employeeId: 'employee-1',
        shiftId: 'shift-1',
        workDate: '2026-11-16',
      ),
    );
    final success = await bloc.stream.firstWhere(
      (state) => state.operationStatus == ScheduleOperationStatus.success,
    );

    expect(success.operationMessage, 'Jadwal berhasil dibuat.');
    await bloc.close();
  });
}

Dio _client(Map<String, dynamic> Function(RequestOptions) response) {
  final client = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  client.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        try {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: response(options),
            ),
          );
        } on DioException catch (error) {
          handler.reject(error);
        }
      },
    ),
  );
  return client;
}

Map<String, dynamic> _response() => {
  'status': 'ok',
  'data': {
    'schedules': [_scheduleJson()],
    'pagination': {'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
  },
};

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
  'employee': {'id': 'employee-1', 'name': 'Ayu'},
  'shift': {
    'id': 'shift-1',
    'organizationId': 'organization-1',
    'name': 'Shift Pagi',
    'startTime': '08:00',
    'endTime': '16:00',
    'isActive': true,
  },
};
