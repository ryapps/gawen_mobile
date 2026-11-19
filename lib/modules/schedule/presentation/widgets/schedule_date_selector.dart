import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';

class ScheduleDateSelector extends StatelessWidget {
  const ScheduleDateSelector({
    required this.date,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
    this.daysWithAssignments = const {},
    this.onDateSelected,
    super.key,
  });

  final DateTime date;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSelect;
  final Set<String> daysWithAssignments;
  final ValueChanged<DateTime>? onDateSelected;

  @override
  Widget build(BuildContext context) {
    final weekStart = date.subtract(Duration(days: date.weekday - 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onDateSelected == null
                  ? onSelect
                  : () => _selectMonth(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      CupertinoIcons.calendar_today,
                      size: 18,
                      color: GawenColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${GawenDateFormatter.month(date)} ${date.year}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 4),
                    const Icon(CupertinoIcons.chevron_down, size: 18),
                  ],
                ),
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: onPrevious,
              icon: const Icon(CupertinoIcons.chevron_left, size: 18),
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(CupertinoIcons.chevron_right, size: 18),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            final item = weekStart.add(Duration(days: index));
            final selected =
                item.year == date.year &&
                item.month == date.month &&
                item.day == date.day;
            final hasAssignments = daysWithAssignments.contains(_dateKey(item));
            return GestureDetector(
              onTap: selected
                  ? onSelect
                  : onDateSelected == null
                  ? null
                  : () => onDateSelected!(item),
              child: Container(
                width: 38,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? GawenColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      GawenDateFormatter.weekday(item).substring(0, 3),
                      style: TextStyle(
                        fontSize: 10,
                        color: selected ? Colors.white : GawenColors.muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${item.day}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : GawenColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 4,
                      height: 4,
                      child: hasAssignments
                          ? DecoratedBox(
                              decoration: BoxDecoration(
                                color: selected
                                    ? Colors.white
                                    : GawenColors.primary,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  static String _dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';

  Future<void> _selectMonth(BuildContext context) async {
    final selected = await showMonthPicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020, 1),
      lastDate: DateTime(2035, 12),
      headerTitle: Text(
        'Pilih bulan',
        style: GawenTextStyles.sectionTitle.copyWith(
          color: GawenColors.background,
        ),
      ),
      monthPickerDialogSettings: const MonthPickerDialogSettings(
        dialogSettings: PickerDialogSettings(locale: Locale('id', 'ID')),
        actionBarSettings: PickerActionBarSettings(
          confirmWidget: Text('Pilih'),
          cancelWidget: Text('Batal'),
        ),
        dateButtonsSettings: PickerDateButtonsSettings(
          buttonBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          currentMonthTextColor: GawenColors.primary,
          monthTextStyle: TextStyle(
            fontWeight: FontWeight.w800,
            color: GawenColors.text,
          ),
          unselectedMonthsTextColor: GawenColors.muted,
          selectedMonthTextColor: GawenColors.background,
          selectedMonthBackgroundColor: GawenColors.primary,
        ),
      ),
    );
    if (selected != null) {
      final lastDay = DateTime(selected.year, selected.month + 1, 0).day;
      onDateSelected!(
        DateTime(selected.year, selected.month, date.day.clamp(1, lastDay)),
      );
    }
  }
}
