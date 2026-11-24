import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/schedule/data/schedule_repository.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_employee_entity.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';
import 'package:frontend/modules/schedule/presentation/bloc/schedule_bloc.dart';
import 'package:frontend/modules/schedule/presentation/pages/schedule_detail_page.dart';
import 'package:frontend/modules/shift/domain/entities/shift_entity.dart';

const _shift = ShiftEntity(
  id: 'shift-1',
  organizationId: 'organization-1',
  name: 'Shift Pagi',
  startTime: '07:00',
  endTime: '15:00',
  capacity: 3,
  isActive: true,
);

void main() {
  final first = _schedule(
    id: 'assignment-1',
    employeeId: 'employee-1',
    employeeName: 'Andi Pratama',
    position: 'Kasir',
    notes: 'Persiapan buka cafe dimulai 15 menit sebelum operasional.',
  );
  final second = _schedule(
    id: 'assignment-2',
    employeeId: 'employee-2',
    employeeName: 'Budi Santoso',
    position: 'Barista',
  );

  testWidgets('schedule detail matches the shift summary and employee layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => ScheduleBloc(ScheduleRepository(client: _client())),
        child: MaterialApp(
          home: Scaffold(
            body: ScheduleDetailPage(
              assignmentId: first.id,
              group: [first, second],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Detail jadwal'), findsOneWidget);
    expect(find.text('Shift Pagi'), findsOneWidget);
    expect(find.text('Publish'), findsOneWidget);
    expect(find.text('18 Mei 2026'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('15:00'), findsOneWidget);
    expect(find.text('Karyawan bertugas'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Andi Pratama'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Catatan shift'), findsOneWidget);
    final notesField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('schedule-notes')),
    );
    expect(notesField.initialValue, first.notes);
    expect(find.text('Hapus jadwal'), findsOneWidget);
    expect(find.text('Edit jadwal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('delete button confirms deletion of all grouped assignments', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => ScheduleBloc(ScheduleRepository(client: _client())),
        child: MaterialApp(
          home: Scaffold(
            body: ScheduleDetailPage(
              assignmentId: first.id,
              group: [first, second],
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Hapus jadwal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Hapus jadwal?'), findsOneWidget);
    expect(
      find.text(
        'Semua 2 jadwal karyawan pada shift Shift Pagi akan dihapus.',
      ),
      findsOneWidget,
    );
    expect(find.text('Batal'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Detail jadwal'), findsOneWidget);
  });
}

ScheduleEntity _schedule({
  required String id,
  required String employeeId,
  required String employeeName,
  required String position,
  String? notes,
}) => ScheduleEntity(
  id: id,
  organizationId: 'organization-1',
  employeeId: employeeId,
  shiftId: _shift.id,
  workDate: DateTime(2026, 5, 18),
  startTime: _shift.startTime,
  endTime: _shift.endTime,
  startsAt: DateTime(2026, 5, 18, 7),
  endsAt: DateTime(2026, 5, 18, 15),
  status: ScheduleStatus.published,
  employee: ScheduleEmployeeEntity(
    id: employeeId,
    name: employeeName,
    position: position,
  ),
  shift: _shift,
  notes: notes,
  capacitySummary: const ScheduleCapacitySummary(
    shiftId: 'shift-1',
    workDate: '2026-05-18',
    capacity: 3,
    filled: 2,
    remaining: 1,
    isFull: false,
  ),
);

Dio _client() {
  final client = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
  client.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.resolve(
        Response(
          requestOptions: options,
          statusCode: 200,
          data: {'status': 'ok', 'data': <String, dynamic>{}},
        ),
      ),
    ),
  );
  return client;
}
