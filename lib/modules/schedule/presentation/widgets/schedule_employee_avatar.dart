import 'package:material_ui/material_ui.dart';

import '../../domain/entities/schedule_employee_entity.dart';

class ScheduleEmployeeAvatar extends StatelessWidget {
  const ScheduleEmployeeAvatar({
    required this.employee,
    this.radius = 18,
    super.key,
  });

  final ScheduleEmployeeEntity employee;
  final double radius;

  static const _colors = <({Color background, Color foreground})>[
    (background: Color(0xFFE3F2FD), foreground: Color(0xFF1565C0)),
    (background: Color(0xFFE8F5E9), foreground: Color(0xFF2E7D32)),
    (background: Color(0xFFFFF3E0), foreground: Color(0xFFEF6C00)),
    (background: Color(0xFFFCE4EC), foreground: Color(0xFFC2185B)),
    (background: Color(0xFFEDE7F6), foreground: Color(0xFF5E35B1)),
    (background: Color(0xFFE0F7FA), foreground: Color(0xFF00838F)),
    (background: Color(0xFFFFFDE7), foreground: Color(0xFF9E7B00)),
    (background: Color(0xFFFBE9E7), foreground: Color(0xFFD84315)),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _colors[_colorIndex(employee.id)];
    final name = employee.name.trim();

    return CircleAvatar(
      radius: radius,
      backgroundColor: color.background,
      backgroundImage: employee.photoProfile == null
          ? null
          : NetworkImage(employee.photoProfile!),
      child: employee.photoProfile == null
          ? Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: TextStyle(
                color: color.foreground,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }

  static int _colorIndex(String employeeId) {
    var hash = 0;
    for (final codeUnit in employeeId.codeUnits) {
      hash = (hash * 31 + codeUnit) & 0x7FFFFFFF;
    }
    return hash % _colors.length;
  }
}
