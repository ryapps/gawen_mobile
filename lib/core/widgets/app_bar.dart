import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'gawen_text.dart';

class GawenAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GawenAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.action,
    this.leadingWidth,
    this.isLeadingEnabled = false,
    this.onBack,
    this.height = 70.0,
  });

  final String? title;
  final String? subtitle;
  final Widget? action;
  final double? leadingWidth;
  final bool isLeadingEnabled;
  final VoidCallback? onBack;
  final double? height;
  @override
  Size get preferredSize => Size.fromHeight(height ?? 70.0);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            GawenSectionTitle(title!, style: const TextStyle(fontSize: 18)),
          if (subtitle != null) ...[
            const SizedBox(height: GawenSpacing.xs),
            GawenCaption(subtitle!),
          ],
        ],
      ),
    ),
    leading: isLeadingEnabled
        ? Padding(
          padding: const EdgeInsets.only(left: 20.0),
          child: SizedBox(
              child: Center(
                child: IconButton(
                  tooltip: 'Kembali',
                  style: IconButton.styleFrom(
                    overlayColor: GawenColors.primarySoft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(GawenRadius.xl),
                      side: const BorderSide(color: GawenColors.border),
                    ),
                  ),
                  icon: const Icon(
                    CupertinoIcons.chevron_back,
                    color: GawenColors.text,
                  ),
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
        )
        : null,
    leadingWidth: isLeadingEnabled ? leadingWidth : 0,
    centerTitle: false,
    actions: [action ?? const SizedBox(width: 4), const SizedBox(width: 20)],
  );
}

typedef CustomAppBar = GawenAppBar;
