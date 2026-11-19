import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

class ShiftStatusBadge extends StatelessWidget {
  const ShiftStatusBadge({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: isActive ? GawenColors.successSoft : GawenColors.border,
      borderRadius: BorderRadius.circular(GawenRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? GawenColors.primaryDark : GawenColors.muted,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          isActive ? 'Aktif' : 'Nonaktif',
          style: TextStyle(
            color: isActive ? GawenColors.primaryDark : GawenColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
