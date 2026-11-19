import '../../../shift/domain/entities/shift_entity.dart';
import 'schedule_employee_entity.dart';

enum ScheduleStatus { draft, published, cancelled }

class ScheduleCapacitySummary {
  const ScheduleCapacitySummary({
    required this.shiftId,
    required this.workDate,
    required this.capacity,
    required this.filled,
    required this.remaining,
    required this.isFull,
  });

  final String shiftId;
  final String workDate;
  final int capacity;
  final int filled;
  final int remaining;
  final bool isFull;
}

class ScheduleEntity {
  const ScheduleEntity({
    required this.id,
    required this.organizationId,
    required this.employeeId,
    required this.shiftId,
    required this.workDate,
    required this.startTime,
    required this.endTime,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    required this.employee,
    this.shift,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.capacitySummary,
  });

  final String id;
  final String organizationId;
  final String employeeId;
  final String? shiftId;
  final DateTime workDate;
  final String startTime;
  final String endTime;
  final DateTime startsAt;
  final DateTime endsAt;
  final ScheduleStatus status;
  final ScheduleEmployeeEntity employee;
  final ShiftEntity? shift;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ScheduleCapacitySummary? capacitySummary;

  int get durationMinutes => endsAt.difference(startsAt).inMinutes;

  bool get crossesMidnight => endsAt.day != startsAt.day;
}

class SchedulePagination {
  const SchedulePagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;
}
