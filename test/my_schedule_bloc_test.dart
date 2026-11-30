import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/network/api_failure.dart';
import 'package:frontend/modules/schedule/domain/entities/my_schedule_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_employee_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_coworker_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';
import 'package:frontend/modules/schedule/domain/repositories/my_schedule_repository.dart';
import 'package:frontend/modules/schedule/presentation/bloc/my_schedule_bloc.dart';

void main() {
  final firstSchedule = MyScheduleEntity(
    id: 'assignment-1',
    organizationId: 'organization-1',
    employeeId: 'employee-1',
    shiftId: 'shift-1',
    workDate: DateTime(2026, 11, 20),
    startTime: '20:00',
    endTime: '04:00',
    startsAt: DateTime.utc(2026, 11, 20, 20),
    endsAt: DateTime.utc(2026, 11, 21, 4),
    status: ScheduleStatus.published,
    employee: ScheduleEmployeeEntity(id: 'employee-1', name: 'Ayu'),
    coworkers: const [
      ScheduleCoworkerEntity(
        assignmentId: 'assignment-3',
        employee: ScheduleEmployeeEntity(
          id: 'employee-2',
          name: 'Budi Santoso',
          position: 'Barista',
        ),
      ),
    ],
  );
  final secondSchedule = MyScheduleEntity(
    id: 'assignment-2',
    organizationId: 'organization-1',
    employeeId: 'employee-1',
    shiftId: 'shift-1',
    workDate: DateTime(2026, 11, 21),
    startTime: '08:00',
    endTime: '16:00',
    startsAt: DateTime.utc(2026, 11, 21, 8),
    endsAt: DateTime.utc(2026, 11, 21, 16),
    status: ScheduleStatus.published,
    employee: ScheduleEmployeeEntity(id: 'employee-1', name: 'Ayu'),
  );

  test('starts with the initial state', () async {
    final bloc = MyScheduleBloc(_FakeMyScheduleRepository());

    expect(bloc.state.loadStatus, MyScheduleLoadStatus.initial);
    expect(bloc.state.detailStatus, MyScheduleDetailStatus.initial);
    expect(bloc.state.schedules, isEmpty);
    await bloc.close();
  });

  test('loads schedules and stores the selected date range', () async {
    final repository = _FakeMyScheduleRepository()
      ..onLoad = (_, _) async => _collection([firstSchedule]);
    final bloc = MyScheduleBloc(repository);
    final loaded = _nextState(
      bloc,
      (state) => state.loadStatus == MyScheduleLoadStatus.loaded,
    );

    bloc.add(
      const MyScheduleLoadRequested(
        startDate: '2026-11-20',
        endDate: '2026-11-30',
      ),
    );
    final state = await loaded;

    expect(repository.requestedRanges, [('2026-11-20', '2026-11-30')]);
    expect(state.schedules, [firstSchedule]);
    expect(state.startDate, '2026-11-20');
    expect(state.endDate, '2026-11-30');
    expect(state.isRefreshing, isFalse);
    await bloc.close();
  });

  test('reports an empty result', () async {
    final repository = _FakeMyScheduleRepository()
      ..onLoad = (_, _) async => _collection([]);
    final bloc = MyScheduleBloc(repository);
    final empty = _nextState(
      bloc,
      (state) => state.loadStatus == MyScheduleLoadStatus.empty,
    );

    bloc.add(
      const MyScheduleLoadRequested(
        startDate: '2026-11-20',
        endDate: '2026-11-20',
      ),
    );

    expect((await empty).schedules, isEmpty);
    await bloc.close();
  });

  test('reports repository failures as an error state', () async {
    final repository = _FakeMyScheduleRepository()
      ..onLoad = (_, _) async {
        throw const ApiFailure('Jadwal tidak dapat dimuat.');
      };
    final bloc = MyScheduleBloc(repository);
    final failed = _nextState(
      bloc,
      (state) => state.loadStatus == MyScheduleLoadStatus.error,
    );

    bloc.add(
      const MyScheduleLoadRequested(
        startDate: '2026-11-20',
        endDate: '2026-11-30',
      ),
    );

    expect((await failed).loadMessage, 'Jadwal tidak dapat dimuat.');
    await bloc.close();
  });

  test('refresh preserves the current data while loading', () async {
    final refreshResult = Completer<MyScheduleCollection>();
    var callCount = 0;
    final repository = _FakeMyScheduleRepository()
      ..onLoad = (_, _) {
        callCount++;
        return callCount == 1
            ? Future.value(_collection([firstSchedule]))
            : refreshResult.future;
      };
    final bloc = MyScheduleBloc(repository);
    final loaded = _nextState(
      bloc,
      (state) => state.loadStatus == MyScheduleLoadStatus.loaded,
    );

    bloc.add(
      const MyScheduleLoadRequested(
        startDate: '2026-11-20',
        endDate: '2026-11-30',
      ),
    );
    await loaded;
    final refreshing = _nextState(bloc, (state) => state.isRefreshing);
    bloc.add(const MyScheduleRefreshRequested());
    final refreshState = await refreshing;

    expect(refreshState.schedules, [firstSchedule]);
    expect(refreshState.startDate, '2026-11-20');
    expect(refreshState.endDate, '2026-11-30');

    final empty = _nextState(
      bloc,
      (state) => state.loadStatus == MyScheduleLoadStatus.empty,
    );
    refreshResult.complete(_collection([]));
    expect((await empty).schedules, isEmpty);
    expect(repository.requestedRanges.last, ('2026-11-20', '2026-11-30'));
    await bloc.close();
  });

  test('date range changes load the new range', () async {
    final repository = _FakeMyScheduleRepository()
      ..onLoad = (_, _) async => _collection([secondSchedule]);
    final bloc = MyScheduleBloc(repository);
    final loaded = _nextState(
      bloc,
      (state) => state.loadStatus == MyScheduleLoadStatus.loaded,
    );

    bloc.add(
      const MyScheduleDateRangeChanged(
        startDate: '2026-11-21',
        endDate: '2026-11-22',
      ),
    );
    final state = await loaded;

    expect(repository.requestedRanges, [('2026-11-21', '2026-11-22')]);
    expect(state.schedules, [secondSchedule]);
    expect(state.startDate, '2026-11-21');
    expect(state.endDate, '2026-11-22');
    await bloc.close();
  });

  test(
    'invalid date ranges fail locally without a repository request',
    () async {
      final repository = _FakeMyScheduleRepository();
      final bloc = MyScheduleBloc(repository);
      final failed = _nextState(
        bloc,
        (state) => state.loadStatus == MyScheduleLoadStatus.error,
      );

      bloc.add(
        const MyScheduleLoadRequested(
          startDate: '2026-02-30',
          endDate: '2026-03-01',
        ),
      );

      final state = await failed;
      expect(state.loadMessage, contains('YYYY-MM-DD'));
      expect(repository.requestedRanges, isEmpty);
      await bloc.close();
    },
  );

  test('detail load succeeds', () async {
    final repository = _FakeMyScheduleRepository()
      ..onDetail = (_) async => firstSchedule;
    final bloc = MyScheduleBloc(repository);
    final loaded = _nextState(
      bloc,
      (state) => state.detailStatus == MyScheduleDetailStatus.loaded,
    );

    bloc.add(const MyScheduleDetailRequested('assignment-1'));
    final state = await loaded;

    expect(repository.requestedScheduleIds, ['assignment-1']);
    expect(state.selectedSchedule, firstSchedule);
    expect(state.selectedSchedule?.coworkers, hasLength(1));
    expect(
      state.selectedSchedule?.coworkers.single.employee.name,
      'Budi Santoso',
    );
    await bloc.close();
  });

  test(
    'detail load keeps an empty coworker list in the loaded state',
    () async {
      final repository = _FakeMyScheduleRepository()
        ..onDetail = (_) async => secondSchedule;
      final bloc = MyScheduleBloc(repository);
      final loaded = _nextState(
        bloc,
        (state) => state.detailStatus == MyScheduleDetailStatus.loaded,
      );

      bloc.add(const MyScheduleDetailRequested('assignment-2'));

      expect((await loaded).selectedSchedule?.coworkers, isEmpty);
      await bloc.close();
    },
  );

  test('detail load failure is exposed in detail state', () async {
    final repository = _FakeMyScheduleRepository()
      ..onDetail = (_) async {
        throw const ApiFailure('Jadwal tidak ditemukan.');
      };
    final bloc = MyScheduleBloc(repository);
    final failed = _nextState(
      bloc,
      (state) => state.detailStatus == MyScheduleDetailStatus.error,
    );

    bloc.add(const MyScheduleDetailRequested('missing'));

    expect((await failed).detailMessage, 'Jadwal tidak ditemukan.');
    await bloc.close();
  });

  test(
    'the latest detail request wins when an earlier response is slower',
    () async {
      final firstRequest = Completer<MyScheduleEntity>();
      final latestRequest = Completer<MyScheduleEntity>();
      final repository = _FakeMyScheduleRepository()
        ..onDetail = (id) =>
            id == 'assignment-1' ? firstRequest.future : latestRequest.future;
      final bloc = MyScheduleBloc(repository);
      final latestLoaded = _nextState(
        bloc,
        (state) =>
            state.detailStatus == MyScheduleDetailStatus.loaded &&
            state.selectedSchedule?.id == 'assignment-2',
      );

      bloc.add(const MyScheduleDetailRequested('assignment-1'));
      bloc.add(const MyScheduleDetailRequested('assignment-2'));
      await _waitUntil(() => repository.requestedScheduleIds.length == 2);

      latestRequest.complete(secondSchedule);
      expect((await latestLoaded).selectedSchedule, secondSchedule);

      firstRequest.complete(firstSchedule);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.selectedSchedule, secondSchedule);
      await bloc.close();
    },
  );

  test(
    'a slower earlier range request cannot overwrite the latest result',
    () async {
      final firstRequest = Completer<MyScheduleCollection>();
      final latestRequest = Completer<MyScheduleCollection>();
      final repository = _FakeMyScheduleRepository()
        ..onLoad = (startDate, _) => switch (startDate) {
          '2026-11-20' => firstRequest.future,
          '2026-11-21' => latestRequest.future,
          _ => Future.value(_collection([])),
        };
      final bloc = MyScheduleBloc(repository);
      final latestLoaded = _nextState(
        bloc,
        (state) =>
            state.loadStatus == MyScheduleLoadStatus.loaded &&
            state.startDate == '2026-11-21',
      );

      bloc.add(
        const MyScheduleLoadRequested(
          startDate: '2026-11-20',
          endDate: '2026-11-20',
        ),
      );
      bloc.add(
        const MyScheduleDateRangeChanged(
          startDate: '2026-11-21',
          endDate: '2026-11-21',
        ),
      );
      await _waitUntil(() => repository.requestedRanges.length == 2);

      latestRequest.complete(_collection([secondSchedule]));
      final latestState = await latestLoaded;
      expect(latestState.schedules, [secondSchedule]);

      firstRequest.complete(_collection([firstSchedule]));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.startDate, '2026-11-21');
      expect(bloc.state.schedules, [secondSchedule]);
      await bloc.close();
    },
  );
}

Future<MyScheduleState> _nextState(
  MyScheduleBloc bloc,
  bool Function(MyScheduleState) test,
) => bloc.stream.firstWhere(test);

Future<void> _waitUntil(bool Function() test) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (test()) return;
    await Future<void>.delayed(Duration.zero);
  }
  fail('Expected condition was not reached.');
}

MyScheduleCollection _collection(List<MyScheduleEntity> schedules) => (
  schedules: schedules,
  capacitySummaries: const <ScheduleCapacitySummary>[],
);

class _FakeMyScheduleRepository implements MyScheduleRepository {
  Future<MyScheduleCollection> Function(String, String)? onLoad;
  Future<MyScheduleEntity> Function(String)? onDetail;
  final requestedRanges = <(String, String)>[];
  final requestedScheduleIds = <String>[];

  @override
  Future<MyScheduleCollection> getMySchedules({
    required String startDate,
    required String endDate,
  }) {
    requestedRanges.add((startDate, endDate));
    return onLoad?.call(startDate, endDate) ?? Future.value(_collection([]));
  }

  @override
  Future<MyScheduleEntity> getMyScheduleDetail(String scheduleId) {
    requestedScheduleIds.add(scheduleId);
    return onDetail?.call(scheduleId) ?? Future.value(firstFakeSchedule);
  }
}

final firstFakeSchedule = MyScheduleEntity(
  id: 'assignment-1',
  organizationId: 'organization-1',
  employeeId: 'employee-1',
  shiftId: 'shift-1',
  workDate: DateTime(2026, 11, 20),
  startTime: '20:00',
  endTime: '04:00',
  startsAt: DateTime.utc(2026, 11, 20, 20),
  endsAt: DateTime.utc(2026, 11, 21, 4),
  status: ScheduleStatus.published,
  employee: ScheduleEmployeeEntity(id: 'employee-1', name: 'Ayu'),
);
