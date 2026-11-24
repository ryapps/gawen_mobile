import '../../domain/entities/schedule_entity.dart';

sealed class ScheduleEvent {
  const ScheduleEvent();
}

final class ScheduleLoadRequested extends ScheduleEvent {
  const ScheduleLoadRequested({
    required this.startDate,
    required this.endDate,
    this.employeeId,
    this.shiftId,
    this.page = 1,
    this.limit = 20,
  });

  final String startDate;
  final String endDate;
  final String? employeeId;
  final String? shiftId;
  final int page;
  final int limit;
}

final class ScheduleDetailRequested extends ScheduleEvent {
  const ScheduleDetailRequested(this.assignmentId);

  final String assignmentId;
}

class ScheduleCreateRequested extends ScheduleEvent {
  const ScheduleCreateRequested({
    required this.employeeId,
    required this.shiftId,
    required this.workDate,
    this.status = ScheduleStatus.draft,
    this.notes,
  });

  final String employeeId;
  final String shiftId;
  final String workDate;
  final ScheduleStatus status;
  final String? notes;
}

final class EmployeeAssignmentRequested extends ScheduleCreateRequested {
  const EmployeeAssignmentRequested({
    required super.employeeId,
    required super.shiftId,
    required super.workDate,
    super.status,
    super.notes,
  });
}

final class ScheduleBulkCreateRequested extends ScheduleEvent {
  const ScheduleBulkCreateRequested({
    required this.employeeIds,
    required this.shiftId,
    required this.workDate,
    this.status = ScheduleStatus.draft,
    this.notes,
  });

  final List<String> employeeIds;
  final String shiftId;
  final String workDate;
  final ScheduleStatus status;
  final String? notes;
}

final class ScheduleUpdateRequested extends ScheduleEvent {
  const ScheduleUpdateRequested({
    required this.assignmentId,
    this.employeeId,
    this.shiftId,
    this.workDate,
    this.status,
    this.notes,
    this.notesProvided = false,
  });

  final String assignmentId;
  final String? employeeId;
  final String? shiftId;
  final String? workDate;
  final ScheduleStatus? status;
  final String? notes;
  final bool notesProvided;
}

final class ScheduleBulkUpdateRequested extends ScheduleEvent {
  const ScheduleBulkUpdateRequested({
    required this.assignmentIds,
    required this.employeeIds,
    required this.shiftId,
    required this.workDate,
    required this.status,
    required this.notes,
  });

  final List<String> assignmentIds;
  final List<String> employeeIds;
  final String shiftId;
  final String workDate;
  final ScheduleStatus status;
  final String? notes;
}

final class ScheduleDeleteRequested extends ScheduleEvent {
  const ScheduleDeleteRequested(this.assignmentId);

  final String assignmentId;
}

final class ScheduleBulkDeleteRequested extends ScheduleEvent {
  const ScheduleBulkDeleteRequested(this.assignmentIds);

  final List<String> assignmentIds;
}

final class UnscheduledEmployeesRequested extends ScheduleEvent {
  const UnscheduledEmployeesRequested(this.workDate);

  final String workDate;
}

final class MyScheduleLoadRequested extends ScheduleEvent {
  const MyScheduleLoadRequested({
    required this.startDate,
    required this.endDate,
  });

  final String startDate;
  final String endDate;
}

final class MyScheduleDetailRequested extends ScheduleEvent {
  const MyScheduleDetailRequested(this.assignmentId);

  final String assignmentId;
}

final class ScheduleStateResetRequested extends ScheduleEvent {
  const ScheduleStateResetRequested();
}
