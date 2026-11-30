import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../../core/widgets/gawen_popup_menu_button.dart';
import '../../../shift/domain/entities/shift_entity.dart';
import '../../domain/entities/schedule_entity.dart';
import 'schedule_employee_avatar.dart';
import 'schedule_status_badge.dart';
import 'schedule_shift_period_icon.dart';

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
  final ValueChanged<List<ScheduleEntity>> onDelete;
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
    return GawenCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ScheduleShiftPeriodIcon(
                startTime: rawStartTime,
                containerSize: 52,
                iconSize: 28,
                borderRadius: 16,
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
                GawenPopupMenuButton<String>(
                  tooltip: 'Aksi jadwal',
                  triggerColor: GawenColors.muted,
                  actions: const [
                    GawenPopupMenuAction(
                      value: 'delete',
                      label: 'Hapus jadwal',
                      icon: Icons.delete_outline_rounded,
                      isDestructive: true,
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'delete') onDelete(schedules);
                  },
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
                                .map((item) => item.employee.position?.trim())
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
              if (first != null)
                ScheduleStatusBadge(
                  status: first.status,
                  style: ScheduleStatusBadgeStyle.card,
                  label: first.status == ScheduleStatus.published
                      ? 'Terjadwal'
                      : null,
                ),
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
                  color: isComplete ? GawenColors.muted : GawenColors.warning,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
