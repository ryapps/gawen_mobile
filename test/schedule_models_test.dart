import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/schedule/data/models/schedule_model.dart';
import 'package:frontend/modules/schedule/domain/entities/schedule_entity.dart';

void main() {
  final json = {
    'id': 'assignment-1',
    'organizationId': 'organization-1',
    'employeeId': 'employee-1',
    'shiftId': 'shift-1',
    'workDate': '2026-11-16',
    'startTime': '20:00',
    'endTime': '04:00',
    'startsAt': '2026-11-16T20:00:00.000Z',
    'endsAt': '2026-11-17T04:00:00.000Z',
    'status': 'DRAFT',
    'notes': 'Tutup kasir setelah shift.',
    'capacitySummary': {
      'shiftId': 'shift-1',
      'workDate': '2026-11-16',
      'capacity': 3,
      'filled': 1,
      'remaining': 2,
      'isFull': false,
    },
    'employee': {
      'id': 'employee-1',
      'userId': 'user-1',
      'name': 'Ayu',
      'photoProfile': null,
      'position': 'Kasir',
      'email': 'ayu@example.test',
      'phone': null,
    },
    'shift': {
      'id': 'shift-1',
      'organizationId': 'organization-1',
      'name': 'Shift Malam',
      'startTime': '20:00',
      'endTime': '04:00',
      'isActive': true,
    },
    'createdAt': '2026-11-15T10:00:00.000Z',
    'updatedAt': '2026-11-15T10:00:00.000Z',
  };

  test('schedule model parses nested employee and shift data', () {
    final schedule = ScheduleModel.fromJson(json);

    expect(schedule.status, ScheduleStatus.draft);
    expect(schedule.notes, 'Tutup kasir setelah shift.');
    expect(schedule.employee.name, 'Ayu');
    expect(schedule.employee.position, 'Kasir');
    expect(schedule.shift?.name, 'Shift Malam');
    expect(schedule.capacitySummary?.capacity, 3);
    expect(schedule.capacitySummary?.filled, 1);
    expect(schedule.capacitySummary?.remaining, 2);
    expect(schedule.durationMinutes, 480);
    expect(schedule.crossesMidnight, isTrue);
    expect(schedule.createdAt, isNotNull);
  });

  test('schedule model serializes the API shape', () {
    final schedule = ScheduleModel.fromJson(json);
    final serialized = schedule.toJson();

    expect(serialized['workDate'], '2026-11-16');
    expect(serialized['status'], 'DRAFT');
    expect(serialized['notes'], 'Tutup kasir setelah shift.');
    expect(serialized['employee'], isA<Map<String, dynamic>>());
    expect(serialized['shift'], isA<Map<String, dynamic>>());
  });

  test('schedule model rejects invalid status and required data', () {
    expect(
      () => ScheduleModel.fromJson({...json, 'status': 'UNKNOWN'}),
      throwsFormatException,
    );
    expect(
      () => ScheduleModel.fromJson({...json, 'employee': null}),
      throwsFormatException,
    );
  });
}
