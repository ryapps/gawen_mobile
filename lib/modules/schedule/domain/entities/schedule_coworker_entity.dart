import 'schedule_employee_entity.dart';

class ScheduleCoworkerEntity {
  const ScheduleCoworkerEntity({
    required this.assignmentId,
    required this.employee,
  });

  final String assignmentId;
  final ScheduleEmployeeEntity employee;
}
