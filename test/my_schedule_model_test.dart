import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/modules/schedule/data/models/my_schedule_model.dart';
import 'package:frontend/modules/schedule/domain/entities/my_schedule_entity.dart';

void main() {
  test('parses schedule snapshots and overnight timestamps from the API', () {
    final model = MyScheduleModel.fromJson(_myScheduleJson());
    final entity = model.toEntity();

    expect(entity, isA<MyScheduleEntity>());
    expect(entity.id, 'assignment-1');
    expect(entity.workDate.toIso8601String().substring(0, 10), '2026-11-20');
    expect(entity.startTimeSnapshot, '20:00');
    expect(entity.endTimeSnapshot, '04:00');
    expect(entity.startsAt, DateTime.parse('2026-11-20T20:00:00.000Z'));
    expect(entity.endsAt, DateTime.parse('2026-11-21T04:00:00.000Z'));
    expect(entity.crossesMidnight, isTrue);
    expect(entity.shift?.startTime, '18:00');
    expect(entity.shift?.endTime, '02:00');
    expect(entity.createdAt, DateTime.parse('2026-11-01T10:00:00.000Z'));
    expect(entity.updatedAt, DateTime.parse('2026-11-02T10:00:00.000Z'));
  });

  test('accepts nullable shift, notes, and timestamps', () {
    final json = _myScheduleJson()
      ..['shiftId'] = null
      ..['shift'] = null
      ..['notes'] = null
      ..['createdAt'] = null
      ..['updatedAt'] = null;

    final entity = MyScheduleModel.fromJson(json).toEntity();

    expect(entity.shiftId, isNull);
    expect(entity.shift, isNull);
    expect(entity.notes, isNull);
    expect(entity.createdAt, isNull);
    expect(entity.updatedAt, isNull);
    expect(entity.startTimeSnapshot, '20:00');
    expect(entity.endTimeSnapshot, '04:00');
    expect(entity.coworkers, isEmpty);
  });

  test('parses multiple coworkers and nullable employee profile fields', () {
    final json = _myScheduleJson()
      ..['coworkers'] = [
        {
          'id': 'assignment-2',
          'employee': {
            'id': 'employee-2',
            'name': 'John Doe',
            'position': 'Kasir',
            'photoProfile': 'https://example.test/john.png',
          },
        },
        {
          'id': 'assignment-3',
          'employee': {
            'id': 'employee-3',
            'name': 'Jane Doe',
            'position': null,
            'photoProfile': null,
          },
        },
      ];

    final entity = MyScheduleModel.fromJson(json).toEntity();

    expect(entity.coworkers, hasLength(2));
    expect(entity.coworkers.first.assignmentId, 'assignment-2');
    expect(entity.coworkers.first.employee.id, 'employee-2');
    expect(entity.coworkers.first.employee.name, 'John Doe');
    expect(entity.coworkers.first.employee.position, 'Kasir');
    expect(
      entity.coworkers.first.employee.photoProfile,
      'https://example.test/john.png',
    );
    expect(entity.coworkers.last.assignmentId, 'assignment-3');
    expect(entity.coworkers.last.employee.position, isNull);
    expect(entity.coworkers.last.employee.photoProfile, isNull);
  });

  test('accepts empty, missing, and null coworkers for compatibility', () {
    final empty = _myScheduleJson()..['coworkers'] = [];
    final nullCoworkers = _myScheduleJson()..['coworkers'] = null;

    expect(MyScheduleModel.fromJson(empty).toEntity().coworkers, isEmpty);
    expect(
      MyScheduleModel.fromJson(_myScheduleJson()).toEntity().coworkers,
      isEmpty,
    );
    expect(
      MyScheduleModel.fromJson(nullCoworkers).toEntity().coworkers,
      isEmpty,
    );
  });

  test('rejects invalid API schedule payloads', () {
    final json = _myScheduleJson()..['startsAt'] = 'not-a-date';

    expect(
      () => MyScheduleModel.fromJson(json),
      throwsA(isA<FormatException>()),
    );
  });
}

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
  'employee': {
    'id': 'employee-1',
    'userId': 'user-1',
    'name': 'Ayu',
    'position': 'Kasir',
  },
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
