import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../../core/widgets/gawen_text.dart';
import 'schedule_shift_period_icon.dart';
import '../../domain/entities/my_schedule_entity.dart';

class EmployeeScheduleCard extends StatelessWidget {
  const EmployeeScheduleCard({
    super.key,
    required this.schedule,
    required this.onTap,
  });

  final MyScheduleEntity schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shiftName = schedule.shift?.name ?? 'Nama shift tidak tersedia';
    final startTime = _formatTime(schedule.startTimeSnapshot);
    final endTime = _formatTime(schedule.endTimeSnapshot);
    final position = schedule.employee.position?.trim();
    final positionLabel = position == null || position.isEmpty
        ? 'Posisi tidak tersedia'
        : position;
    final details =
        '$positionLabel | ${_formatDuration(schedule.durationMinutes)}';

    return GawenCard(
      margin: const EdgeInsets.only(bottom: GawenSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: GawenSpacing.lg,
        vertical: GawenSpacing.lg,
      ),
      onTap: onTap,
      child: Row(
        children: [
          SizedBox(
            width: schedule.crossesMidnight ? 68 : 50,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TimeLabel(startTime),
                const SizedBox(height: GawenSpacing.md),
                _TimeLabel(
                  endTime,
                  suffix: schedule.crossesMidnight ? 'Besok' : null,
                ),
              ],
            ),
          ),
          const _ScheduleTimeline(),
          const SizedBox(width: GawenSpacing.md),
          ScheduleShiftPeriodIcon(
            startTime: schedule.startTimeSnapshot,
            containerSize: 40,
            iconSize: 21,
          ),
          const SizedBox(width: GawenSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GawenSectionTitle(
                  shiftName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, height: 1.3),
                ),
                const SizedBox(height: GawenSpacing.xs),
                GawenCaption(
                  details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: GawenSpacing.xs),
          const Icon(
            CupertinoIcons.chevron_right,
            size: 15,
            color: GawenColors.muted,
          ),
        ],
      ),
    );
  }

  String _formatTime(String time) =>
      GawenTimeFormatter.format24Hour(time).replaceAll(':', '.');

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours == 0) return '$remainingMinutes menit';
    if (remainingMinutes == 0) return '$hours jam';
    return '$hours jam $remainingMinutes menit';
  }
}

class _TimeLabel extends StatelessWidget {
  const _TimeLabel(this.time, {this.suffix});

  final String time;
  final String? suffix;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(
        child: GawenBodyText(
          time,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      if (suffix != null) ...[
        const SizedBox(width: 2),
        GawenCaption(
          suffix!,
          style: const TextStyle(
            color: GawenColors.primaryDark,
            fontSize: 9,
            height: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ],
  );
}

class _ScheduleTimeline extends StatelessWidget {
  const _ScheduleTimeline();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 10,
    height: 42,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 5,
          bottom: 5,
          child: Container(width: 2, color: GawenColors.border),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: _TimelineDot(color: GawenColors.primary),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _TimelineDot(color: GawenColors.muted),
        ),
      ],
    ),
  );
}

class _TimelineDot extends StatelessWidget {
  const _TimelineDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: GawenColors.surface,
      shape: BoxShape.circle,
      border: Border.all(color: color, width: 2),
    ),
  );
}
