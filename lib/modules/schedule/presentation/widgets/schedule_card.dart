import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../shift/domain/entities/shift_entity.dart';
import '../../domain/entities/schedule_entity.dart';
import 'schedule_employee_avatar.dart';

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    required this.schedules,
    required this.onTap,
    required this.onDelete,
    this.capacitySummary,
    this.shift,
    super.key,
  });

  final List<ScheduleEntity> schedules;
  final VoidCallback onTap;
  final ValueChanged<ScheduleEntity> onDelete;
  final ScheduleCapacitySummary? capacitySummary;
  final ShiftEntity? shift;

  @override
  Widget build(BuildContext context) {
    final first = schedules.isEmpty ? null : schedules.first;
    final selectedShift = first?.shift ?? shift;
    final assignedCount = capacitySummary?.filled;
    final capacity = capacitySummary?.capacity ?? selectedShift?.capacity;
    final isComplete = capacitySummary?.isFull ?? false;
    final rawStartTime = first?.startTime ?? selectedShift?.startTime;
    final startTime = GawenTimeFormatter.format24Hour(rawStartTime);
    final endTime = GawenTimeFormatter.format24Hour(
      first?.endTime ?? selectedShift?.endTime,
    );
    final durationMinutes =
        first?.durationMinutes ?? selectedShift?.durationMinutes ?? 0;
    final shiftName = selectedShift?.name ?? 'Shift';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(GawenRadius.xl),
        side: const BorderSide(color: GawenColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _shiftColor(rawStartTime ?? '--:--'),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _shiftIcon(rawStartTime ?? '--:--'),
                      color: _shiftIconColor(rawStartTime ?? '--:--'),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shiftName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_outlined,
                              size: 15,
                              color: GawenColors.muted,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '$startTime – $endTime',
                              style: const TextStyle(
                                color: GawenColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              '•',
                              style: TextStyle(color: GawenColors.muted),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${durationMinutes ~/ 60} jam',
                              style: const TextStyle(
                                color: GawenColors.muted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (first != null)
                    PopupMenuButton<String>(
                      icon: const Icon(
                        CupertinoIcons.ellipsis,
                        size: 20,
                        color: GawenColors.muted,
                      ),
                      onSelected: (value) {
                        if (value == 'delete') onDelete(first);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  SizedBox(
                    width: 70,
                    height: 36,
                    child: Stack(
                      children: [
                        for (
                          var index = 0;
                          index < schedules.length && index < 3;
                          index++
                        )
                          Positioned(
                            left: index * 25,
                            child: ScheduleEmployeeAvatar(
                              employee: schedules[index].employee,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assignedCount == null || capacity == null
                              ? '$shiftName • Kapasitas tidak tersedia'
                              : '$assignedCount dari $capacity karyawan',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          schedules.isEmpty
                              ? 'Ketuk untuk menambahkan karyawan'
                              : schedules
                                    .map(
                                      (item) => item.employee.position?.trim(),
                                    )
                                    .whereType<String>()
                                    .where((position) => position.isNotEmpty)
                                    .join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: GawenColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_right,
                    color: GawenColors.muted,
                    size: 24,
                  ),
                ],
              ),

              const Divider(height: 24),
              Row(
                children: [
                  if (first != null) _StatusBadge(status: first.status),
                  const Spacer(),
                  Icon(
                    isComplete
                        ? CupertinoIcons.checkmark_circle_fill
                        : CupertinoIcons.exclamationmark_triangle,
                    size: 16,
                    color: isComplete ? GawenColors.muted : GawenColors.warning,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    capacitySummary == null
                        ? 'Kapasitas tidak tersedia'
                        : isComplete
                        ? 'Kapasitas penuh'
                        : assignedCount == 0
                        ? 'Belum ada karyawan'
                        : '${capacitySummary!.remaining} slot tersedia',
                    style: TextStyle(
                      color: isComplete
                          ? GawenColors.muted
                          : GawenColors.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final ScheduleStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (status) {
      ScheduleStatus.published => (
        'Publish',
        GawenColors.primaryDark,
        GawenColors.primarySoft,
      ),
      ScheduleStatus.draft => (
        'Draf',
        GawenColors.muted,
        GawenColors.background,
      ),
      ScheduleStatus.cancelled => (
        'Dibatalkan',
        GawenColors.error,
        GawenColors.errorSoft,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(GawenRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status == ScheduleStatus.published
                ? Icons.check_rounded
                : Icons.circle,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

enum _ShiftTimePeriod { morning, afternoon, night }

_ShiftTimePeriod _shiftTimePeriod(String? time) {
  if (time == null) return _ShiftTimePeriod.morning;
  final hour = int.tryParse(time.split(':').first);
  if (hour == null) return _ShiftTimePeriod.morning;
  if (hour < 12) return _ShiftTimePeriod.morning;
  if (hour < 18) return _ShiftTimePeriod.afternoon;
  return _ShiftTimePeriod.night;
}

Color _shiftColor(String? time) => switch (_shiftTimePeriod(time)) {
  _ShiftTimePeriod.morning => GawenColors.warningSoft,
  _ShiftTimePeriod.afternoon => GawenColors.warningSoft,
  _ShiftTimePeriod.night => GawenColors.infoSoft,
};

Color _shiftIconColor(String? time) => switch (_shiftTimePeriod(time)) {
  _ShiftTimePeriod.morning => GawenColors.warning,
  _ShiftTimePeriod.afternoon => GawenColors.warning,
  _ShiftTimePeriod.night => GawenColors.info,
};

IconData _shiftIcon(String? time) => switch (_shiftTimePeriod(time)) {
  _ShiftTimePeriod.morning => CupertinoIcons.sunrise,
  _ShiftTimePeriod.afternoon => CupertinoIcons.sun_max,
  _ShiftTimePeriod.night => CupertinoIcons.moon,
};
