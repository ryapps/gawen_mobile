import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/schedule_entity.dart';

enum ScheduleStatusBadgeStyle { card, detail }

class ScheduleStatusBadge extends StatelessWidget {
  const ScheduleStatusBadge({
    required this.status,
    this.style = ScheduleStatusBadgeStyle.detail,
    this.label,
    super.key,
  });

  final ScheduleStatus status;
  final ScheduleStatusBadgeStyle style;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (defaultLabel, color, background) = switch (status) {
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
    final isCardStyle = style == ScheduleStatusBadgeStyle.card;

    return Container(
      padding: isCardStyle
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
          : const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(
          isCardStyle ? GawenRadius.sm : GawenRadius.pill,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScheduleStatusIcon(status: status, size: isCardStyle ? 14 : 11),
          SizedBox(width: isCardStyle ? 4 : 3),
          Text(
            label ?? defaultLabel,
            style: TextStyle(
              color: color,
              fontSize: isCardStyle ? 12 : 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ScheduleStatusIcon extends StatelessWidget {
  const ScheduleStatusIcon({required this.status, this.size = 14, super.key});

  final ScheduleStatus status;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    status == ScheduleStatus.published ? Icons.check_rounded : Icons.circle,
    size: size,
    color: switch (status) {
      ScheduleStatus.published => GawenColors.primaryDark,
      ScheduleStatus.draft => GawenColors.muted,
      ScheduleStatus.cancelled => GawenColors.error,
    },
  );
}
