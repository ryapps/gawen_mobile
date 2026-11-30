import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/gawen_duration_formatter.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../domain/entities/my_schedule_entity.dart';
import '../../domain/entities/schedule_entity.dart';
import 'schedule_shift_period_icon.dart';
import 'schedule_status_badge.dart';

class EmployeeShiftOverviewCard extends StatelessWidget {
  const EmployeeShiftOverviewCard({super.key, required this.schedule});

  final MyScheduleEntity schedule;

  @override
  Widget build(BuildContext context) {
    final endingDate = schedule.crossesMidnight
        ? DateTime(
            schedule.workDate.year,
            schedule.workDate.month,
            schedule.workDate.day + 1,
          )
        : schedule.workDate;

    return Container(
      padding: const EdgeInsets.all(GawenSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF7FAFF), Color(0xFFE2F8EB)],
        ),
        borderRadius: BorderRadius.circular(GawenRadius.lg),
        border: Border.all(color: GawenColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ScheduleShiftPeriodIcon(
                startTime: schedule.startTimeSnapshot,
                containerSize: 40,
                iconSize: 22,
              ),
              const SizedBox(width: GawenSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GawenSectionTitle(
                      schedule.shift?.name ?? 'Nama shift tidak tersedia',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, height: 1.2),
                    ),
                    const SizedBox(height: GawenSpacing.xs),
                    GawenCaption(_formatDate(schedule.workDate)),
                  ],
                ),
              ),
              const SizedBox(width: GawenSpacing.sm),
              ScheduleStatusBadge(
                status: schedule.status,
                label: schedule.status == ScheduleStatus.published
                    ? 'Terjadwal'
                    : null,
              ),
            ],
          ),
          const SizedBox(height: GawenSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: GawenSpacing.md,
              vertical: GawenSpacing.md,
            ),
            decoration: BoxDecoration(
              color: GawenColors.surface,
              borderRadius: BorderRadius.circular(GawenRadius.md),
              border: Border.all(color: const Color(0xFFE9EEF4)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _TimePoint(
                        label: 'MULAI',
                        time: _formatTime(schedule.startTimeSnapshot),
                        date: _formatDate(schedule.workDate),
                        align: CrossAxisAlignment.start,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: GawenSpacing.xs,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: GawenSpacing.sm,
                              vertical: GawenSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: GawenColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(
                                GawenRadius.pill,
                              ),
                            ),
                            child: GawenCaption(
                              GawenDurationFormatter.formatMinutes(
                                schedule.durationMinutes,
                              ),
                              maxLines: 1,
                              style: const TextStyle(
                                color: GawenColors.primaryDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: GawenSpacing.xs),
                          const Icon(
                            CupertinoIcons.arrow_right,
                            color: GawenColors.primaryDark,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _TimePoint(
                        label: 'SELESAI',
                        time: _formatTime(schedule.endTimeSnapshot),
                        date: _formatDate(endingDate),
                        align: CrossAxisAlignment.end,
                      ),
                    ),
                  ],
                ),
                if (schedule.crossesMidnight) ...[
                  const SizedBox(height: GawenSpacing.sm),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: GawenCaption(
                      'Berakhir pada hari berikutnya',
                      style: TextStyle(
                        color: GawenColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimePoint extends StatelessWidget {
  const _TimePoint({
    required this.label,
    required this.time,
    required this.date,
    required this.align,
  });

  final String label;
  final String time;
  final String date;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: align,
    children: [
      GawenCaption(
        label,
        style: const TextStyle(
          color: GawenColors.text,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      const SizedBox(height: GawenSpacing.xs),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: align == CrossAxisAlignment.end
            ? Alignment.centerRight
            : Alignment.centerLeft,
        child: Text(
          time,
          maxLines: 1,
          style: const TextStyle(
            color: GawenColors.text,
            fontSize: 30,
            height: 1.1,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
        ),
      ),
      const SizedBox(height: GawenSpacing.xs),
      GawenCaption(
        date,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align == CrossAxisAlignment.end
            ? TextAlign.end
            : TextAlign.start,
        style: const TextStyle(fontSize: 10),
      ),
    ],
  );
}

String _formatDate(DateTime date) =>
    '${GawenDateFormatter.weekday(date)}, ${GawenDateFormatter.longDate(date)}';

String _formatTime(String value) =>
    GawenTimeFormatter.format24Hour(value).replaceAll(':', '.');
