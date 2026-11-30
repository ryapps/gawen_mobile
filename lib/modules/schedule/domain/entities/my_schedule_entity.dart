import 'schedule_entity.dart';
import 'schedule_coworker_entity.dart';

class MyScheduleEntity extends ScheduleEntity {
  const MyScheduleEntity({
    required super.id,
    required super.organizationId,
    required super.employeeId,
    required super.shiftId,
    required super.workDate,
    required super.startTime,
    required super.endTime,
    required super.startsAt,
    required super.endsAt,
    required super.status,
    required super.employee,
    super.shift,
    super.notes,
    super.createdAt,
    super.updatedAt,
    super.capacitySummary,
    this.coworkers = const [],
  });

  final List<ScheduleCoworkerEntity> coworkers;

  String get startTimeSnapshot => startTime;
  String get endTimeSnapshot => endTime;
}
