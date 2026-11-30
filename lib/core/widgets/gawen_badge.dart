import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GawenBadge extends StatelessWidget {
  const GawenBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.icon,
    this.leading,
    this.padding = const EdgeInsets.symmetric(
      horizontal: GawenSpacing.md,
      vertical: GawenSpacing.xs,
    ),
    this.borderRadius = GawenRadius.pill,
    this.fontSize = 12,
    this.fontWeight = FontWeight.w700,
  }) : assert(icon == null || leading == null);

  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData? icon;
  final Widget? leading;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(borderRadius),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null || icon != null) ...[
          if (leading != null) leading! else Icon(icon, size: 14, color: color),
          const SizedBox(width: GawenSpacing.xs),
        ],
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: fontWeight,
          ),
        ),
      ],
    ),
  );
}
