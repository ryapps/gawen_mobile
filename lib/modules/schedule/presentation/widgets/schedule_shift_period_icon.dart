import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../core/theme/app_theme.dart';

class ScheduleShiftPeriodIcon extends StatelessWidget {
  const ScheduleShiftPeriodIcon({
    required this.startTime,
    this.containerSize = 42,
    this.iconSize = 24,
    this.borderRadius = GawenRadius.md,
    super.key,
  });

  final String? startTime;
  final double containerSize;
  final double iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final period = _periodFor(startTime);
    final isNight = period == _ShiftPeriod.night;
    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        color: isNight ? GawenColors.infoSoft : GawenColors.warningSoft,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        switch (period) {
          _ShiftPeriod.morning => CupertinoIcons.sunrise,
          _ShiftPeriod.afternoon => CupertinoIcons.sun_max,
          _ShiftPeriod.night => CupertinoIcons.moon,
        },
        color: isNight ? GawenColors.info : GawenColors.warning,
        size: iconSize,
      ),
    );
  }

  _ShiftPeriod _periodFor(String? time) {
    final hour = time == null ? null : int.tryParse(time.split(':').first);
    if (hour == null || hour < 12) return _ShiftPeriod.morning;
    if (hour < 18) return _ShiftPeriod.afternoon;
    return _ShiftPeriod.night;
  }
}

enum _ShiftPeriod { morning, afternoon, night }
