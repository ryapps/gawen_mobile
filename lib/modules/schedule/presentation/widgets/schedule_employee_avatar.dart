import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/gawen_employee_avatar.dart';
import '../../domain/entities/schedule_employee_entity.dart';

class ScheduleEmployeeAvatar extends StatelessWidget {
  const ScheduleEmployeeAvatar({
    required this.employee,
    this.radius = 18,
    super.key,
  });

  final ScheduleEmployeeEntity employee;
  final double radius;

  @override
  Widget build(BuildContext context) => GawenEmployeeAvatar(
    employeeId: employee.id,
    name: employee.name,
    imageUrl: employee.photoProfile,
    size: radius * 2,
  );
}
