import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_badge.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../domain/entities/schedule_coworker_entity.dart';
import 'schedule_employee_avatar.dart';

class ScheduleCoworkersSection extends StatelessWidget {
  const ScheduleCoworkersSection({super.key, required this.coworkers});

  final List<ScheduleCoworkerEntity> coworkers;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const GawenSectionTitle(
            'Rekan Kerja dalam Shift',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(width: GawenSpacing.sm),
          if (coworkers.isNotEmpty)
            GawenBadge(
              label: '${coworkers.length} orang',
              color: GawenColors.primaryDark,
              backgroundColor: GawenColors.primarySoft,
            ),
        ],
      ),
      const SizedBox(height: GawenSpacing.sm),
      GawenCard(
        padding: const EdgeInsets.all(GawenSpacing.md),
        borderRadius: GawenRadius.lg,
        child: coworkers.isEmpty
            ? const GawenCaption(
                'Belum ada rekan kerja lain yang dijadwalkan pada shift ini.',
              )
            : Column(
                children: [
                  for (var index = 0; index < coworkers.length; index++) ...[
                    if (index > 0) const _CoworkerDivider(),
                    _CoworkerRow(coworker: coworkers[index]),
                  ],
                ],
              ),
      ),
    ],
  );
}

class _CoworkerRow extends StatelessWidget {
  const _CoworkerRow({required this.coworker});

  final ScheduleCoworkerEntity coworker;

  @override
  Widget build(BuildContext context) {
    final employee = coworker.employee;
    final position = employee.position?.trim();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GawenSpacing.xs),
      child: Row(
        children: [
          ScheduleEmployeeAvatar(employee: employee, radius: 22),
          const SizedBox(width: GawenSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GawenBodyText(
                  employee.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (position?.isNotEmpty == true) ...[
                  const SizedBox(height: GawenSpacing.xs),
                  GawenCaption(position!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CoworkerDivider extends StatelessWidget {
  const _CoworkerDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: GawenSpacing.xs),
    child: Divider(height: 1, color: GawenColors.border),
  );
}
