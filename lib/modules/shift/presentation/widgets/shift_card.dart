import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_popup_menu_button.dart';
import '../../domain/entities/shift_entity.dart';
import 'shift_status_badge.dart';

class ShiftCard extends StatelessWidget {
  const ShiftCard({
    super.key,
    required this.shift,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  final ShiftEntity shift;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  IconData get _icon {
    final hour = int.tryParse(shift.startTime.split(':').first) ?? 12;
    if (hour < 11) return CupertinoIcons.sunrise;
    if (hour < 18) return CupertinoIcons.sun_max;
    return CupertinoIcons.moon;
  }

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(GawenRadius.lg),
      side: const BorderSide(color: GawenColors.border),
    ),
    color: GawenColors.background,
    child: Padding(
      padding: const EdgeInsets.all(GawenSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: shift.isActive
                  ? shift.startTime == '18:00'
                        ? GawenColors.infoSoft
                        : GawenColors.warningSoft
                  : GawenColors.background,
              borderRadius: BorderRadius.circular(GawenRadius.md),
            ),
            child: Icon(
              _icon,
              color: shift.isActive
                  ? shift.startTime == '18:00'
                        ? GawenColors.info
                        : GawenColors.warning
                  : GawenColors.muted,
            ),
          ),
          const SizedBox(width: GawenSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shift.name, style: GawenTextStyles.sectionTitle),
                const SizedBox(height: GawenSpacing.xs),
                Text(
                  '${shift.startTime} — ${shift.endTime}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: GawenSpacing.xs),
                Text(
                  [
                    if (shift.formattedDuration != null)
                      shift.formattedDuration!,
                    if (shift.crossesMidnight) 'Hari berikutnya',
                  ].join(' • '),
                  style: GawenTextStyles.caption,
                ),
                const SizedBox(height: GawenSpacing.sm),
                ShiftStatusBadge(isActive: shift.isActive),
              ],
            ),
          ),
          GawenPopupMenuButton<String>(
            tooltip: 'Aksi shift',
            actions: [
              const GawenPopupMenuAction(
                value: 'edit',
                label: 'Edit Shift',
                icon: Icons.edit_outlined,
              ),
              GawenPopupMenuAction(
                value: 'toggle',
                label: shift.isActive ? 'Nonaktifkan' : 'Aktifkan',
                icon: shift.isActive
                    ? Icons.close_rounded
                    : Icons.check_rounded,
              ),
              const GawenPopupMenuAction(
                value: 'delete',
                label: 'Hapus Shift',
                icon: Icons.delete_outline_rounded,
                isDestructive: true,
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  onEdit();
                case 'toggle':
                  onToggle();
                case 'delete':
                  onDelete();
              }
            },
            child: Icon(CupertinoIcons.ellipsis, color: GawenColors.muted),
          ),
        ],
      ),
    ),
  );
}
