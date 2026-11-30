import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_badge.dart';

class ShiftStatusBadge extends StatelessWidget {
  const ShiftStatusBadge({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) => GawenBadge(
    label: isActive ? 'Aktif' : 'Nonaktif',
    color: isActive ? GawenColors.primaryDark : GawenColors.muted,
    backgroundColor: isActive ? GawenColors.successSoft : GawenColors.border,
    leading: Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: isActive ? GawenColors.primaryDark : GawenColors.muted,
        shape: BoxShape.circle,
      ),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    fontSize: 11,
  );
}
