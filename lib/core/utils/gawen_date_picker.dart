import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../theme/app_theme.dart';

final _minimumDate = DateTime(2020);
final _maximumDate = DateTime(2035, 12, 31);

Future<DateTime?> showGawenDatePicker(
  BuildContext context, {
  required DateTime initialDate,
}) => _showGawenPicker(
  context,
  initialDate: initialDate,
  view: DateRangePickerView.month,
);

Future<DateTime?> showGawenMonthPicker(
  BuildContext context, {
  required DateTime initialDate,
}) => _showGawenPicker(
  context,
  initialDate: initialDate,
  view: DateRangePickerView.year,
  allowViewNavigation: false,
  title: 'Pilih bulan',
);

Future<DateTime?> _showGawenPicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateRangePickerView view,
  bool allowViewNavigation = true,
  String? title,
}) {
  final selectedDate = DateTime(
    initialDate.year,
    initialDate.month,
    initialDate.day,
  );
  final boundedInitialDate = selectedDate.isBefore(_minimumDate)
      ? _minimumDate
      : selectedDate.isAfter(_maximumDate)
      ? _maximumDate
      : selectedDate;

  return showDialog<DateTime>(
    context: context,
    builder: (dialogContext) {
      var currentSelection = boundedInitialDate;

      return StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GawenRadius.xl),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(GawenSpacing.md),
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: GawenSpacing.xs,
                          bottom: GawenSpacing.sm,
                        ),
                        child: Text(
                          title,
                          style: GawenTextStyles.sectionTitle,
                        ),
                      ),
                    ),
                  ],
                  SfDateRangePicker(
                    view: view,
                    selectionMode: DateRangePickerSelectionMode.single,
                    initialSelectedDate: boundedInitialDate,
                    initialDisplayDate: boundedInitialDate,
                    minDate: _minimumDate,
                    maxDate: _maximumDate,
                    allowViewNavigation: allowViewNavigation,
                    showNavigationArrow: true,
                    showActionButtons: false,
                    monthFormat: 'MMMM',
                    selectionColor: GawenColors.primary,
                    selectionTextStyle: const TextStyle(color: Colors.white),
                    todayHighlightColor: GawenColors.primary,
                    backgroundColor: Colors.white,
                    headerStyle: const DateRangePickerHeaderStyle(
                      textStyle: TextStyle(
                        color: GawenColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      backgroundColor: Colors.white,
                    ),
                    monthViewSettings: DateRangePickerMonthViewSettings(
                      firstDayOfWeek: DateTime.monday,
                      viewHeaderStyle: DateRangePickerViewHeaderStyle(
                        textStyle: const TextStyle(
                          color: GawenColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    monthCellStyle: const DateRangePickerMonthCellStyle(
                      textStyle: TextStyle(color: GawenColors.text),
                      todayTextStyle: TextStyle(
                        color: GawenColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    yearCellStyle: const DateRangePickerYearCellStyle(
                      textStyle: TextStyle(color: GawenColors.text),
                      todayTextStyle: TextStyle(
                        color: GawenColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onSelectionChanged: (args) {
                      if (args.value is DateTime) {
                        setDialogState(() {
                          currentSelection = _dateOnly(args.value as DateTime);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: GawenSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        style: TextButton.styleFrom(
                          foregroundColor: GawenColors.muted,
                        ),
                        child: const Text('Batal'),
                      ),
                      const SizedBox(width: GawenSpacing.sm),
                      FilledButton(
                        onPressed: () => Navigator.of(
                          dialogContext,
                        ).pop(currentSelection),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(50, 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: GawenSpacing.lg,
                          ),
                          backgroundColor: GawenColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Pilih'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
