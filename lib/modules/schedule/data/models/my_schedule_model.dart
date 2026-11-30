import '../../domain/entities/my_schedule_entity.dart';
import '../../domain/entities/schedule_coworker_entity.dart';
import 'schedule_coworker_model.dart';
import 'schedule_model.dart';

class MyScheduleModel extends MyScheduleEntity {
  const MyScheduleModel({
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
    super.coworkers = const [],
  });

  factory MyScheduleModel.fromJson(Map<String, dynamic> json) {
    final schedule = ScheduleModel.fromJson(json);
    final coworkers = _coworkerList(json['coworkers']);
    return MyScheduleModel(
      id: schedule.id,
      organizationId: schedule.organizationId,
      employeeId: schedule.employeeId,
      shiftId: schedule.shiftId,
      workDate: schedule.workDate,
      startTime: schedule.startTime,
      endTime: schedule.endTime,
      startsAt: schedule.startsAt,
      endsAt: schedule.endsAt,
      status: schedule.status,
      employee: schedule.employee,
      shift: schedule.shift,
      notes: schedule.notes,
      createdAt: schedule.createdAt,
      updatedAt: schedule.updatedAt,
      capacitySummary: schedule.capacitySummary,
      coworkers: coworkers,
    );
  }

  MyScheduleEntity toEntity() => MyScheduleEntity(
    id: id,
    organizationId: organizationId,
    employeeId: employeeId,
    shiftId: shiftId,
    workDate: workDate,
    startTime: startTimeSnapshot,
    endTime: endTimeSnapshot,
    startsAt: startsAt,
    endsAt: endsAt,
    status: status,
    employee: employee,
    shift: shift,
    notes: notes,
    createdAt: createdAt,
    updatedAt: updatedAt,
    capacitySummary: capacitySummary,
    coworkers: coworkers,
  );
}

List<ScheduleCoworkerEntity> _coworkerList(Object? value) {
  if (value == null) return const [];
  if (value is! List || value.any((item) => item is! Map<String, dynamic>)) {
    throw const FormatException('Data rekan kerja jadwal tidak valid.');
  }
  return value
      .cast<Map<String, dynamic>>()
      .map(ScheduleCoworkerModel.fromJson)
      .toList(growable: false);
}
