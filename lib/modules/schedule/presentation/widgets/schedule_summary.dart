import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/schedule_entity.dart';

class ScheduleSummary extends StatelessWidget {
  const ScheduleSummary({required this.state, super.key});

  final ScheduleStateData state;

  @override
  Widget build(BuildContext context) {
    final employees = state.schedules.map((item) => item.employeeId).toSet();
    final shifts = state.schedules
        .where((item) => item.shiftId != null)
        .map((item) => item.shiftId)
        .toSet();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _Stat(
            value: '${employees.length}',
            label: 'Karyawan',
            icon: CupertinoIcons.person_2,
            unit: 'orang',
          ),
          _Stat(
            value: '${shifts.length}',
            label: 'Total shift',
            icon: CupertinoIcons.calendar,
            unit: 'shift',
          ),
          _Stat(
            value: '${state.remainingSlots}',
            label: 'Belum terisi',
            icon: CupertinoIcons.exclamationmark_triangle,
            unit: 'slot',
            color: GawenColors.warning,
          ),
        ],
      ),
    );
  }
}

class ScheduleStateData {
  const ScheduleStateData({
    required this.schedules,
    required this.remainingSlots,
  });

  final List<ScheduleEntity> schedules;
  final int remainingSlots;
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.icon,
    required this.unit,
    this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final String unit;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(right: BorderSide(color: GawenColors.border, width: 1)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color ?? GawenColors.primaryDark),
              const SizedBox(width: 4),
              Text(
                label,
                style: GawenTextStyles.label.copyWith(
                  color: GawenColors.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value.length == 1 ? '0$value' : value,
                style: TextStyle(
                  color: color ?? GawenColors.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: const TextStyle(
                  color: GawenColors.text,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
