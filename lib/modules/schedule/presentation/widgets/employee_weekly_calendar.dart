import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/gawen_card.dart';

class EmployeeWeeklyCalendar extends StatelessWidget {
  const EmployeeWeeklyCalendar({
    super.key,
    required this.selectedDate,
    required this.datesWithSchedules,
    required this.onDateSelected,
    required this.onPreviousWeek,
    required this.onNextWeek,
  });

  final DateTime selectedDate;
  final Set<String> datesWithSchedules;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;

  @override
  Widget build(BuildContext context) {
    final weekStart = selectedDate.subtract(
      Duration(days: selectedDate.weekday - DateTime.monday),
    );
    final dates = List.generate(
      7,
      (index) =>
          DateTime(weekStart.year, weekStart.month, weekStart.day + index),
    );
    return GawenCard(
      padding: const EdgeInsets.all(GawenSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _monthYear(dates.first, dates.last),
                  style: GawenTextStyles.sectionTitle,
                ),
              ),
              _WeekButton(
                tooltip: 'Minggu sebelumnya',
                icon: CupertinoIcons.chevron_left,
                onPressed: onPreviousWeek,
              ),
              const SizedBox(width: GawenSpacing.xs),
              _WeekButton(
                tooltip: 'Minggu berikutnya',
                icon: CupertinoIcons.chevron_right,
                onPressed: onNextWeek,
              ),
            ],
          ),
          const SizedBox(height: GawenSpacing.md),
          Row(
            children: [
              for (final date in dates)
                Expanded(
                  child: _DayButton(
                    date: date,
                    selected: _sameDay(date, selectedDate),
                    hasSchedule: datesWithSchedules.contains(
                      GawenDateFormatter.apiDate(date),
                    ),
                    isToday: _sameDay(date, DateTime.now()),
                    onTap: () => onDateSelected(date),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _monthYear(DateTime first, DateTime last) {
    final firstMonth = GawenDateFormatter.month(first);
    final lastMonth = GawenDateFormatter.month(last);
    if (first.year == last.year && first.month == last.month) {
      return '$firstMonth ${first.year}';
    }
    if (first.year == last.year) {
      return '$firstMonth – $lastMonth ${last.year}';
    }
    return '$firstMonth ${first.year} – $lastMonth ${last.year}';
  }

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _WeekButton extends StatelessWidget {
  const _WeekButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 48,
    height: 48,
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      color: GawenColors.text,
      style: IconButton.styleFrom(
        backgroundColor: GawenColors.background,
        shape: const CircleBorder(),
      ),
    ),
  );
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.date,
    required this.selected,
    required this.hasSchedule,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool hasSchedule;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : GawenColors.text;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${GawenDateFormatter.weekday(date)}, ${GawenDateFormatter.longDate(date)}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GawenRadius.md),
        child: SizedBox(
          height: 76,
          child: Column(
            children: [
              const SizedBox(height: GawenSpacing.xs),
              Text(
                _weekdayInitial(),
                style: TextStyle(
                  color: selected ? foreground : GawenColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: GawenSpacing.xs),
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? GawenColors.primary : Colors.transparent,
                  shape: BoxShape.circle,
                  border: isToday && !selected
                      ? Border.all(color: GawenColors.primary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13,
                    fontWeight: selected || isToday
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 5,
                child: hasSchedule
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: selected ? Colors.white : GawenColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const SizedBox(width: 5, height: 5),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _weekdayInitial() => GawenDateFormatter.weekday(date).substring(0, 3);
}
