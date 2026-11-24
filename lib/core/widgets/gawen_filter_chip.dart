import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GawenFilterChip extends StatelessWidget {
  const GawenFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    selectedColor: GawenColors.primary,
    backgroundColor: Colors.white,
    labelPadding: const EdgeInsets.symmetric(horizontal: GawenSpacing.xs),
    padding: const EdgeInsets.symmetric(
      horizontal: GawenSpacing.sm,
      vertical: GawenSpacing.xs,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(GawenRadius.pill),
      side: BorderSide(
        color: selected ? GawenColors.primary : GawenColors.border,
      ),
    ),
    labelStyle: TextStyle(
      color: selected ? Colors.white : GawenColors.text,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      fontSize: 12,
    ),
    onSelected: onSelected,
  );
}
