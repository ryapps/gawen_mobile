import '../../domain/entities/schedule_coworker_entity.dart';
import 'schedule_employee_model.dart';

class ScheduleCoworkerModel extends ScheduleCoworkerEntity {
  const ScheduleCoworkerModel({
    required super.assignmentId,
    required super.employee,
  });

  factory ScheduleCoworkerModel.fromJson(Map<String, dynamic> json) {
    final assignmentId = json['id'];
    final employee = json['employee'];
    if (assignmentId is! String || employee is! Map<String, dynamic>) {
      throw const FormatException('Data rekan kerja jadwal tidak valid.');
    }

    return ScheduleCoworkerModel(
      assignmentId: assignmentId,
      employee: ScheduleEmployeeModel.fromJson(employee),
    );
  }
}
