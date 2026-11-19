import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/gawen_filter_chip.dart';

enum ScheduleStatusFilter { all, published, draft, cancelled }

class ScheduleGroupedHeader extends StatelessWidget {
  const ScheduleGroupedHeader({
    required this.date,
    required this.shiftCount,
    required this.selectedFilter,
    required this.onFilterChanged,
    super.key,
  });

  final DateTime date;
  final int shiftCount;
  final ScheduleStatusFilter selectedFilter;
  final ValueChanged<ScheduleStatusFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            '${GawenDateFormatter.weekday(date)}, ${date.day} ${GawenDateFormatter.month(date)}',
            style: const TextStyle(
              color: GawenColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          if (_isToday)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: GawenColors.primarySoft,
                borderRadius: BorderRadius.circular(GawenRadius.pill),
              ),
              child: const Text(
                'Hari ini',
                style: TextStyle(
                  color: GawenColors.primaryDark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const Spacer(),
          Text(
            '$shiftCount shift',
            style: const TextStyle(
              color: GawenColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            GawenFilterChip(
              label: 'Semua',
              selected: selectedFilter == ScheduleStatusFilter.all,
              onSelected: (_) => onFilterChanged(ScheduleStatusFilter.all),
            ),
            SizedBox(width: 8),
            GawenFilterChip(
              label: 'Publish',
              selected: selectedFilter == ScheduleStatusFilter.published,
              onSelected: (_) =>
                  onFilterChanged(ScheduleStatusFilter.published),
            ),
            SizedBox(width: 8),
            GawenFilterChip(
              label: 'Draf',
              selected: selectedFilter == ScheduleStatusFilter.draft,
              onSelected: (_) => onFilterChanged(ScheduleStatusFilter.draft),
            ),
            SizedBox(width: 8),
            GawenFilterChip(
              label: 'Dibatalkan',
              selected: selectedFilter == ScheduleStatusFilter.cancelled,
              onSelected: (_) =>
                  onFilterChanged(ScheduleStatusFilter.cancelled),
            ),
          ],
        ),
      ),
    ],
  );

  bool get _isToday {
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }
}
