import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:frontend/core/network/api_failure.dart';
import 'package:frontend/modules/auth/data/auth_repository.dart';
import 'package:frontend/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/modules/schedule/domain/entities/my_schedule_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_coworker_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_employee_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';
import 'package:frontend/modules/schedule/domain/repositories/my_schedule_repository.dart';
import 'package:frontend/modules/schedule/presentation/bloc/my_schedule_bloc.dart';
import 'package:frontend/modules/schedule/presentation/pages/employee_my_schedule_page.dart';
import 'package:frontend/modules/schedule/presentation/pages/employee_schedule_detail_page.dart';
import 'package:frontend/modules/schedule/presentation/widgets/employee_schedule_card.dart';
import 'package:frontend/modules/schedule/presentation/widgets/employee_weekly_calendar.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_coworkers_section.dart';
import 'package:frontend/modules/shift/domain/entities/shift_entity.dart';

void main() {
  testWidgets('weekly calendar marks dates and selects a date', (tester) async {
    final selectedDate = DateTime(2026, 11, 18);
    DateTime? tappedDate;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmployeeWeeklyCalendar(
            selectedDate: selectedDate,
            datesWithSchedules: {'2026-11-18'},
            onDateSelected: (date) => tappedDate = date,
            onPreviousWeek: () {},
            onNextWeek: () {},
          ),
        ),
      ),
    );

    expect(find.text('November 2026'), findsOneWidget);

    await tester.tap(find.text('18'));
    expect(tappedDate, selectedDate);
  });

  testWidgets('weekly calendar fits common phone widths', (tester) async {
    for (final width in [360.0, 375.0, 393.0, 430.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmployeeWeeklyCalendar(
              selectedDate: DateTime(2026, 11, 18),
              datesWithSchedules: const {},
              onDateSelected: (_) {},
              onPreviousWeek: () {},
              onNextWeek: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Width $width dp');
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('employee schedule page fits common phone widths', (
    tester,
  ) async {
    final bloc = MyScheduleBloc(_ScheduleRepository());
    final authBloc = AuthBloc(AuthRepository());
    addTearDown(bloc.close);
    addTearDown(authBloc.close);

    for (final width in [360.0, 375.0, 393.0, 430.0]) {
      await tester.binding.setSurfaceSize(Size(width, 800));
      await tester.pumpWidget(_schedulePage(bloc, authBloc));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Width $width dp');
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('schedule card formats an overnight snapshot and opens', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmployeeScheduleCard(
            schedule: _overnightSchedule,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Shift Malam'), findsOneWidget);
    expect(find.text('20.00'), findsOneWidget);
    expect(find.text('04.00'), findsOneWidget);
    expect(find.text('Besok'), findsOneWidget);
    await tester.tap(find.text('Shift Malam'));
    expect(tapped, isTrue);
  });

  testWidgets('employee detail renders backend fields and overnight dates', (
    tester,
  ) async {
    final repository = _ScheduleRepository()
      ..detail = _scheduleWithOptionalFields;
    final bloc = MyScheduleBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_detailPage(bloc));
    await tester.pumpAndSettle();

    expect(repository.requestedDetailIds, ['assignment-1']);
    expect(find.text('Shift Malam'), findsOneWidget);
    expect(find.text('Terjadwal'), findsOneWidget);
    expect(find.text('20.00'), findsOneWidget);
    expect(find.text('04.00'), findsOneWidget);
    expect(find.text('Berakhir pada hari berikutnya'), findsOneWidget);
    expect(find.text('Durasi'), findsOneWidget);
    expect(find.text('8 jam'), findsNWidgets(2));
    expect(find.text('Kasir & Barista'), findsOneWidget);
    expect(find.text('Catatan dari Owner'), findsOneWidget);
    expect(find.text('Siapkan area kasir sebelum mulai.'), findsOneWidget);
    expect(find.text('Rekan Kerja dalam Shift Ini'), findsOneWidget);
    expect(find.text('Dina Larasati'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Anda'), findsNothing);
  });

  testWidgets('employee detail hides unavailable position and notes', (
    tester,
  ) async {
    final repository = _ScheduleRepository()..detail = _overnightSchedule;
    final bloc = MyScheduleBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_detailPage(bloc));
    await tester.pumpAndSettle();

    expect(find.text('Posisi Kamu'), findsNothing);
    expect(find.text('Catatan dari Owner'), findsNothing);
  });

  testWidgets('coworker section renders multiple employees with initials', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleCoworkersSection(
            coworkers: const [
              ScheduleCoworkerEntity(
                assignmentId: 'assignment-2',
                employee: ScheduleEmployeeEntity(
                  id: 'employee-2',
                  name: 'John Doe',
                  position: 'Kasir',
                ),
              ),
              ScheduleCoworkerEntity(
                assignmentId: 'assignment-3',
                employee: ScheduleEmployeeEntity(
                  id: 'employee-3',
                  name: 'Jane Doe',
                  position: 'Barista',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Rekan Kerja dalam Shift Ini'), findsOneWidget);
    expect(
      find.text('Karyawan lain yang dijadwalkan pada shift yang sama.'),
      findsOneWidget,
    );
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('Kasir'), findsOneWidget);
    expect(find.text('Barista'), findsOneWidget);
    expect(find.text('JD'), findsNWidgets(2));
  });

  testWidgets('coworker section shows a compact empty state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ScheduleCoworkersSection(coworkers: [])),
      ),
    );

    expect(
      find.text('Belum ada rekan kerja lain yang dijadwalkan pada shift ini.'),
      findsOneWidget,
    );
    expect(find.text('Anda'), findsNothing);
  });

  testWidgets(
    'coworker section hides missing positions and handles a failed photo',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScheduleCoworkersSection(
              coworkers: const [
                ScheduleCoworkerEntity(
                  assignmentId: 'assignment-2',
                  employee: ScheduleEmployeeEntity(
                    id: 'employee-2',
                    name: 'Long Profile Name Without Position',
                    photoProfile: 'https://unavailable.example.test/avatar.png',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Long Profile Name Without Position'), findsOneWidget);
      expect(find.text('LP'), findsOneWidget);
      expect(find.text('Position'), findsNothing);
    },
  );

  testWidgets('employee detail shows a layout skeleton while loading', (
    tester,
  ) async {
    final repository = _ScheduleRepository()
      ..pendingDetail = Completer<MyScheduleEntity>();
    final bloc = MyScheduleBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_detailPage(bloc));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Shift Malam'), findsNothing);

    repository.pendingDetail!.complete(_overnightSchedule);
    await tester.pumpAndSettle();
    expect(find.text('Shift Malam'), findsOneWidget);
  });

  testWidgets('employee detail reloads when assignmentId changes', (
    tester,
  ) async {
    final repository = _ScheduleRepository()..detail = _overnightSchedule;
    final bloc = MyScheduleBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_detailPage(bloc));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_detailPage(bloc, assignmentId: 'assignment-2'));
    await tester.pumpAndSettle();

    expect(repository.requestedDetailIds, ['assignment-1', 'assignment-2']);
    expect(find.text('Jadwal tidak ditemukan'), findsOneWidget);
  });

  testWidgets('employee detail retries after an API error', (tester) async {
    final repository = _ScheduleRepository()
      ..detailFailure = true
      ..detail = _scheduleWithOptionalFields;
    final bloc = MyScheduleBloc(repository);
    addTearDown(bloc.close);

    await tester.pumpWidget(_detailPage(bloc));
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat jadwal'), findsOneWidget);
    expect(repository.requestedDetailIds, ['assignment-1']);

    repository.detailFailure = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(repository.requestedDetailIds, ['assignment-1', 'assignment-1']);
    expect(find.text('Shift Malam'), findsOneWidget);
  });

  testWidgets('employee detail fits common phone widths and long shift names', (
    tester,
  ) async {
    final repository = _ScheduleRepository()..detail = _longNamedSchedule;
    final bloc = MyScheduleBloc(repository);
    addTearDown(bloc.close);

    for (final width in [360.0, 375.0, 393.0, 430.0]) {
      await tester.binding.setSurfaceSize(Size(width, 820));
      await tester.pumpWidget(_detailPage(bloc));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Width $width dp');
    }
    await tester.binding.setSurfaceSize(null);
  });

  testWidgets('employee schedule page shows loading then empty state', (
    tester,
  ) async {
    final repository = _ScheduleRepository()
      ..pending = Completer<MyScheduleCollection>();
    final bloc = MyScheduleBloc(repository);
    final authBloc = AuthBloc(AuthRepository());
    addTearDown(bloc.close);
    addTearDown(authBloc.close);

    await tester.pumpWidget(_schedulePage(bloc, authBloc));
    await tester.pump();
    expect(find.text('Memuat jadwal'), findsOneWidget);

    repository.pending!.complete((
      schedules: const <MyScheduleEntity>[],
      capacitySummaries: const <ScheduleCapacitySummary>[],
    ));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada jadwal kerja'), findsOneWidget);
    expect(
      find.text('Belum ada jadwal yang tersedia untuk tanggal ini.'),
      findsOneWidget,
    );
  });

  testWidgets('employee schedule page shows error with retry', (tester) async {
    final repository = _ScheduleRepository()..failure = true;
    final bloc = MyScheduleBloc(repository);
    final authBloc = AuthBloc(AuthRepository());
    addTearDown(bloc.close);
    addTearDown(authBloc.close);

    await tester.pumpWidget(_schedulePage(bloc, authBloc));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat jadwal'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });
}

Widget _schedulePage(MyScheduleBloc bloc, AuthBloc authBloc) =>
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: bloc),
        BlocProvider.value(value: authBloc),
      ],
      child: const MaterialApp(home: EmployeeMySchedulePage()),
    );

Widget _detailPage(
  MyScheduleBloc bloc, {
  String assignmentId = 'assignment-1',
}) => MultiBlocProvider(
  providers: [
    BlocProvider.value(value: bloc),
    BlocProvider(create: (_) => AuthBloc(AuthRepository())),
  ],
  child: MaterialApp(
    home: EmployeeScheduleDetailPage(assignmentId: assignmentId),
  ),
);

class _ScheduleRepository implements MyScheduleRepository {
  Completer<MyScheduleCollection>? pending;
  Completer<MyScheduleEntity>? pendingDetail;
  bool failure = false;
  bool detailFailure = false;
  MyScheduleEntity? detail;
  final requestedDetailIds = <String>[];

  @override
  Future<MyScheduleCollection> getMySchedules({
    required String startDate,
    required String endDate,
  }) async {
    if (failure) throw const ApiFailure('Jadwal gagal dimuat.');
    if (pending != null) return pending!.future;
    return (
      schedules: const <MyScheduleEntity>[],
      capacitySummaries: const <ScheduleCapacitySummary>[],
    );
  }

  @override
  Future<MyScheduleEntity> getMyScheduleDetail(String scheduleId) async {
    requestedDetailIds.add(scheduleId);
    if (detailFailure) throw const ApiFailure('Jadwal tidak ditemukan.');
    if (pendingDetail != null) return pendingDetail!.future;
    return detail ?? _overnightSchedule;
  }
}

final _overnightSchedule = MyScheduleEntity(
  id: 'assignment-1',
  organizationId: 'organization-1',
  employeeId: 'employee-1',
  shiftId: 'shift-1',
  workDate: DateTime(2026, 11, 18),
  startTime: '20:00',
  endTime: '04:00',
  startsAt: DateTime(2026, 11, 18, 20),
  endsAt: DateTime(2026, 11, 19, 4),
  status: ScheduleStatus.published,
  employee: const ScheduleEmployeeEntity(id: 'employee-1', name: 'Ayu'),
  shift: const ShiftEntity(
    id: 'shift-1',
    organizationId: 'organization-1',
    name: 'Shift Malam',
    startTime: '18:00',
    endTime: '02:00',
    capacity: 2,
    isActive: true,
  ),
);

final _scheduleWithOptionalFields = MyScheduleEntity(
  id: 'assignment-1',
  organizationId: 'organization-1',
  employeeId: 'employee-1',
  shiftId: 'shift-1',
  workDate: DateTime(2026, 11, 30),
  startTime: '20:00',
  endTime: '04:00',
  startsAt: DateTime.utc(2026, 11, 30, 20),
  endsAt: DateTime.utc(2026, 12, 1, 4),
  status: ScheduleStatus.published,
  notes: 'Siapkan area kasir sebelum mulai.',
  employee: const ScheduleEmployeeEntity(
    id: 'employee-1',
    name: 'Ayu',
    position: 'Kasir & Barista',
  ),
  coworkers: const [
    ScheduleCoworkerEntity(
      assignmentId: 'assignment-2',
      employee: ScheduleEmployeeEntity(
        id: 'employee-2',
        name: 'Dina Larasati',
        position: 'Barista',
      ),
    ),
    ScheduleCoworkerEntity(
      assignmentId: 'assignment-3',
      employee: ScheduleEmployeeEntity(id: 'employee-3', name: 'Budi Santoso'),
    ),
  ],
  shift: const ShiftEntity(
    id: 'shift-1',
    organizationId: 'organization-1',
    name: 'Shift Malam',
    startTime: '20:00',
    endTime: '04:00',
    capacity: 2,
    isActive: true,
  ),
);

final _longNamedSchedule = MyScheduleEntity(
  id: 'assignment-1',
  organizationId: 'organization-1',
  employeeId: 'employee-1',
  shiftId: 'shift-1',
  workDate: DateTime(2026, 11, 30),
  startTime: '08:00',
  endTime: '16:00',
  startsAt: DateTime.utc(2026, 11, 30, 8),
  endsAt: DateTime.utc(2026, 11, 30, 16),
  status: ScheduleStatus.published,
  employee: const ScheduleEmployeeEntity(id: 'employee-1', name: 'Ayu'),
  coworkers: const [
    ScheduleCoworkerEntity(
      assignmentId: 'assignment-2',
      employee: ScheduleEmployeeEntity(
        id: 'employee-2',
        name: 'A Very Long Coworker Name That Should Truncate On Small Screens',
        position: 'Barista',
      ),
    ),
  ],
  shift: const ShiftEntity(
    id: 'shift-1',
    organizationId: 'organization-1',
    name: 'Shift Operasional Pelayanan dan Persiapan Harian',
    startTime: '08:00',
    endTime: '16:00',
    capacity: 2,
    isActive: true,
  ),
);
