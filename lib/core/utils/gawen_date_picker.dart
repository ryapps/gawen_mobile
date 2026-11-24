import 'package:cupertino_calendar_picker/cupertino_calendar_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

Future<DateTime?> showGawenDatePicker(
  BuildContext context, {
  required DateTime initialDate,
}) {
  final minimumDate = DateTime(2020);
  final maximumDate = DateTime(2035, 12, 31);
  final selectedDate = DateTime(
    initialDate.year,
    initialDate.month,
    initialDate.day,
  );
  final boundedInitialDate = selectedDate.isBefore(minimumDate)
      ? minimumDate
      : selectedDate.isAfter(maximumDate)
      ? maximumDate
      : selectedDate;

  return showCupertinoCalendarPicker(
    context,
    minimumDateTime: minimumDate,
    maximumDateTime: maximumDate,
    initialDateTime: boundedInitialDate,
    mainColor: GawenColors.primary,
    horizontalSpacing: 0,
    weekdayDecoration: CalendarWeekdayDecoration(
      textStyle: const TextStyle(
        color: GawenColors.muted,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.none,
        fontFamily: 'Inter',
      ),
    ),
    headerDecoration: CalendarHeaderDecoration(
      monthDateArrowColor: GawenColors.muted,
      forwardButtonColor: GawenColors.muted,
      backwardButtonColor: GawenColors.muted,
      forwardDisabledButtonColor: GawenColors.muted,
      backwardDisabledButtonColor: GawenColors.muted,
      monthDateStyle: const TextStyle(
        color: GawenColors.text,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
    ),
    mode: CupertinoCalendarMode.date,
    actions: [
      CancelCupertinoCalendarAction(
        label: 'Batal',
        decoration: CalendarActionDecoration(
          labelStyle: const TextStyle(
            color: GawenColors.text,
            decoration: TextDecoration.none,
            fontSize: 14,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      ConfirmCupertinoCalendarAction(
        label: 'Pilih',
        decoration: CalendarActionDecoration(
          labelStyle: const TextStyle(
            color: GawenColors.text,
            decoration: TextDecoration.none,
            fontSize: 14,
            fontFamily: 'Inter',
          ),
        ),
      ),
    ],
  );
}
