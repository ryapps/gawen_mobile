import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/modules/employee/domain/entities/employee_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_employee_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';
import 'package:frontend/modules/schedule/data/schedule_repository.dart';
import 'package:frontend/modules/schedule/presentation/bloc/schedule_bloc.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_form.dart';
import 'package:frontend/modules/schedule/presentation/widgets/employee_selection_sheet.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_card.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_date_selector.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_employee_avatar.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_empty_state.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_summary.dart';
import 'package:frontend/modules/shift/domain/entities/shift_entity.dart';

void main() {
  const shift = ShiftEntity(
    id: 'shift-1',
    organizationId: 'organization-1',
    name: 'Shift Pagi',
    startTime: '08:00',
    endTime: '16:00',
    capacity: 3,
    isActive: true,
  );

  testWidgets(
    'schedule card shows empty and partial capacity from API summary',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                ScheduleCard(
                  schedules: const [],
                  shift: shift,
                  capacitySummary: _summary(filled: 0, capacity: 3),
                  onTap: () {},
                  onDelete: (_) {},
                ),
                ScheduleCard(
                  schedules: [_schedule()],
                  shift: shift,
                  capacitySummary: _summary(filled: 2, capacity: 3),
                  onTap: () {},
                  onDelete: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('0 dari 3 karyawan'), findsOneWidget);
      expect(find.text('Belum ada karyawan'), findsOneWidget);
      expect(find.text('Ketuk untuk menambahkan karyawan'), findsOneWidget);
      expect(find.text('2 dari 3 karyawan'), findsOneWidget);
      expect(find.text('1 slot tersedia'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('schedule card identifies a full shift', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleCard(
            schedules: [
              _schedule(),
              _schedule(id: 'assignment-2'),
            ],
            shift: shift,
            capacitySummary: _summary(filled: 3, capacity: 3),
            onTap: () {},
            onDelete: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('3 dari 3 karyawan'), findsOneWidget);
    expect(find.textContaining('Kapasitas penuh'), findsOneWidget);
  });

  testWidgets('schedule summary shows available shift slots', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ScheduleSummary(
            state: ScheduleStateData(schedules: [], remainingSlots: 5),
          ),
        ),
      ),
    );

    expect(find.text('05'), findsOneWidget);
    expect(find.text('slot'), findsOneWidget);
    expect(find.text('Belum terisi'), findsOneWidget);
  });

  testWidgets('empty-state filled button sizes to its content', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(child: ScheduleEmptyState(onCreate: _noop)),
        ),
      ),
    );

    final buttonFinder = find.byWidgetPredicate(
      (widget) => widget is FilledButton,
    );
    final buttonSize = tester.getSize(buttonFinder);
    expect(buttonSize.width, lessThan(400));
  });

  testWidgets('date selector marks only dates with assigned employees', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleDateSelector(
            date: DateTime(2026, 11, 18),
            daysWithAssignments: const {'2026-11-17', '2026-11-18'},
            onPrevious: () {},
            onNext: () {},
            onSelect: () {},
            onDateSelected: (_) {},
          ),
        ),
      ),
    );

    final greenDots = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).shape == BoxShape.circle &&
          (widget.decoration as BoxDecoration).color == GawenColors.primary,
    );
    final assignedDots = find.byWidgetPredicate(
      (widget) =>
          widget is SizedBox &&
          widget.width == 4 &&
          widget.height == 4 &&
          widget.child is DecoratedBox,
    );

    expect(assignedDots, findsNWidgets(2));
    expect(greenDots, findsOneWidget);
  });

  testWidgets('employee avatar background is stable for the same employee ID', (
    tester,
  ) async {
    const employee = ScheduleEmployeeEntity(id: 'employee-1', name: 'Ayu');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              ScheduleEmployeeAvatar(employee: employee),
              ScheduleEmployeeAvatar(employee: employee),
            ],
          ),
        ),
      ),
    );

    final avatars = tester.widgetList<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatars.first.backgroundColor, avatars.last.backgroundColor);
    expect(avatars.first.backgroundColor, isNotNull);
  });

  testWidgets('assignment selection stops at the remaining capacity', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleForm(
            shifts: const [shift],
            employees: const [
              EmployeeEntity(
                id: 'employee-1',
                name: 'Ayu',
                status: EmployeeEmploymentStatus.active,
              ),
              EmployeeEntity(
                id: 'employee-2',
                name: 'Budi',
                status: EmployeeEmploymentStatus.active,
              ),
            ],
            selectedDate: '2026-11-17',
            initialShiftId: shift.id,
            capacitySummaries: [_summary(filled: 2, capacity: 3)],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pilih karyawan'));
    await tester.pumpAndSettle();
    expect(find.text('Anggota tim'), findsOneWidget);
    expect(find.text('0 dipilih'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(EmployeeSelectionSheet),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text && widget.data == 'Ayu' && widget.style?.fontSize == 13,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('1 dipilih'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Ayu'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('employee with an overlapping schedule cannot be assigned', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleForm(
            shifts: const [shift],
            employees: const [
              EmployeeEntity(
                id: 'employee-1',
                name: 'Ayu',
                status: EmployeeEmploymentStatus.active,
              ),
              EmployeeEntity(
                id: 'employee-2',
                name: 'Budi',
                status: EmployeeEmploymentStatus.active,
              ),
            ],
            schedules: [_schedule()],
            selectedDate: '2026-11-17',
            initialShiftId: shift.id,
            capacitySummaries: [_summary(filled: 0, capacity: 3)],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pilih karyawan'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal bentrok'), findsOneWidget);
    await tester.tap(find.text('Ayu'));
    await tester.pump();
    expect(find.text('0 dipilih'), findsOneWidget);

    await tester.tap(find.text('Budi'));
    await tester.pump();
    expect(find.text('1 dipilih'), findsOneWidget);
  });

  testWidgets('full shift disables employee selection and submit', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleForm(
            shifts: const [shift],
            employees: const [
              EmployeeEntity(
                id: 'employee-1',
                name: 'Ayu',
                status: EmployeeEmploymentStatus.active,
              ),
            ],
            selectedDate: '2026-11-17',
            initialShiftId: shift.id,
            capacitySummaries: [_summary(filled: 3, capacity: 3)],
          ),
        ),
      ),
    );

    expect(find.textContaining('Kapasitas penuh'), findsOneWidget);
    expect(find.text('Pilih karyawan'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await tester.scrollUntilVisible(
      find.text('Catatan'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Catatan'), findsOneWidget);
    expect(find.text('Status jadwal'), findsOneWidget);
  });

  testWidgets('edit mode preloads the assignment and sends a bulk update', (
    tester,
  ) async {
    RequestOptions? request;
    final client = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'status': 'ok',
                'data': {
                  'schedules': [_scheduleJson()],
                },
              },
            ),
          );
        },
      ),
    );
    final schedule = _schedule(notes: 'Catatan awal');

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => ScheduleBloc(ScheduleRepository(client: client)),
        child: MaterialApp(
          home: Scaffold(
            body: ScheduleForm(
              shifts: const [shift],
              employees: const [
                EmployeeEntity(
                  id: 'employee-1',
                  name: 'Ayu',
                  status: EmployeeEmploymentStatus.active,
                ),
                EmployeeEntity(
                  id: 'employee-2',
                  name: 'Budi',
                  status: EmployeeEmploymentStatus.active,
                ),
              ],
              selectedDate: '2026-11-17',
              schedule: schedule,
              capacitySummaries: [_summary(filled: 2, capacity: 3)],
              schedules: [schedule],
            ),
          ),
        ),
      ),
    );

    expect(find.text('1 karyawan dipilih'), findsOneWidget);
    expect(find.text('Ayu'), findsOneWidget);
    await tester.tap(find.text('1 karyawan dipilih'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(EmployeeSelectionSheet),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Text &&
              widget.data == 'Ayu' &&
              widget.style?.fontSize == 13,
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Budi'));
    await tester.pump();
    expect(find.text('1 dipilih'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Budi'), findsOneWidget);

    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();

    expect(request?.method, 'PATCH');
    expect(request?.path, '/api/schedules/bulk');
    expect(request?.data, {
      'assignmentIds': ['assignment-1'],
      'employeeIds': ['employee-2'],
      'shiftId': 'shift-1',
      'workDate': '2026-11-17',
      'status': 'DRAFT',
      'notes': 'Catatan awal',
    });
  });

  testWidgets('group edit keeps its employees available without conflicts', (
    tester,
  ) async {
    final first = _schedule(notes: 'Catatan grup');
    final second = _schedule(
      id: 'assignment-2',
      employeeId: 'employee-2',
      employeeName: 'Budi',
      notes: 'Catatan grup',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScheduleForm(
            shifts: const [shift],
            employees: const [
              EmployeeEntity(
                id: 'employee-1',
                name: 'Ayu',
                status: EmployeeEmploymentStatus.active,
              ),
              EmployeeEntity(
                id: 'employee-2',
                name: 'Budi',
                status: EmployeeEmploymentStatus.active,
              ),
            ],
            selectedDate: '2026-11-17',
            editingSchedules: [first, second],
            schedules: [first, second],
            capacitySummaries: [_summary(filled: 2, capacity: 3)],
          ),
        ),
      ),
    );

    expect(find.text('2 karyawan dipilih'), findsOneWidget);
    await tester.tap(find.text('2 karyawan dipilih'));
    await tester.pumpAndSettle();
    expect(find.text('2 dipilih'), findsOneWidget);
    expect(find.text('Jadwal bentrok'), findsNothing);
    expect(find.text('Ayu'), findsWidgets);
    expect(find.text('Budi'), findsWidgets);
  });
}

void _noop() {}

ScheduleCapacitySummary _summary({
  required int filled,
  required int capacity,
}) => ScheduleCapacitySummary(
  shiftId: 'shift-1',
  workDate: '2026-11-17',
  capacity: capacity,
  filled: filled,
  remaining: capacity - filled,
  isFull: filled >= capacity,
);

ScheduleEntity _schedule({
  String id = 'assignment-1',
  String employeeId = 'employee-1',
  String employeeName = 'Ayu',
  String? notes,
}) =>
    ScheduleEntity(
      id: id,
      organizationId: 'organization-1',
      employeeId: employeeId,
      shiftId: 'shift-1',
      workDate: DateTime.utc(2026, 11, 17),
      startTime: '08:00',
      endTime: '16:00',
      startsAt: DateTime.utc(2026, 11, 17, 8),
      endsAt: DateTime.utc(2026, 11, 17, 16),
      status: ScheduleStatus.draft,
      employee: ScheduleEmployeeEntity(id: employeeId, name: employeeName),
      notes: notes,
    );

Map<String, dynamic> _scheduleJson() => {
  'id': 'assignment-1',
  'organizationId': 'organization-1',
  'employeeId': 'employee-1',
  'shiftId': 'shift-1',
  'workDate': '2026-11-17',
  'startTime': '08:00',
  'endTime': '16:00',
  'startsAt': '2026-11-17T08:00:00.000Z',
  'endsAt': '2026-11-17T16:00:00.000Z',
  'status': 'DRAFT',
  'notes': 'Catatan awal',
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
