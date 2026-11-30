import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/gawen_duration_formatter.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../domain/entities/my_schedule_entity.dart';

class EmployeeScheduleInformationSection extends StatelessWidget {
  const EmployeeScheduleInformationSection({super.key, required this.schedule});

  final MyScheduleEntity schedule;

  @override
  Widget build(BuildContext context) {
    final position = schedule.employee.position?.trim();
    final hasPosition = position != null && position.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GawenSectionTitle(
          'Informasi Shift',
          style: TextStyle(fontSize: 18),
        ),
        const SizedBox(height: GawenSpacing.sm),
        GawenCard(
          padding: const EdgeInsets.all(GawenSpacing.md),
          borderRadius: GawenRadius.lg,
          child: Column(
            children: [
              _InformationRow(
                icon: CupertinoIcons.calendar,
                label: 'Tanggal Kerja',
                value:
                    '${GawenDateFormatter.weekday(schedule.workDate)}, '
                    '${GawenDateFormatter.longDate(schedule.workDate)}',
              ),
              const _InformationDivider(),
              _InformationRow(
                icon: CupertinoIcons.time,
                label: 'Jam Kerja',
                value:
                    '${_formatTime(schedule.startTimeSnapshot)} – '
                    '${_formatTime(schedule.endTimeSnapshot)} WIB',
              ),
              const _InformationDivider(),
              _InformationRow(
                icon: CupertinoIcons.hourglass,
                label: 'Durasi',
                value: GawenDurationFormatter.formatMinutes(
                  schedule.durationMinutes,
                ),
              ),
              if (hasPosition) ...[
                const _InformationDivider(),
                _InformationRow(
                  icon: CupertinoIcons.person_crop_rectangle,
                  label: 'Posisi',
                  value: position,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InformationRow extends StatelessWidget {
  const _InformationRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Icon(icon, size: 19, color: GawenColors.primaryDark),
      const SizedBox(width: GawenSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GawenCaption(label),
            const SizedBox(height: GawenSpacing.xs),
            GawenBodyText(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ],
  );
}

class _InformationDivider extends StatelessWidget {
  const _InformationDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: GawenSpacing.sm),
    child: Divider(height: 1, color: Colors.transparent),
  );
}

String _formatTime(String value) =>
    GawenTimeFormatter.format24Hour(value).replaceAll(':', '.');
