import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'gawen_badge.dart';

enum GawenStatus { pending, active, approved, rejected, inactive }

class GawenStatusBadge extends StatelessWidget {
  const GawenStatusBadge({
    super.key,
    required this.status,
    this.label,
    this.icon,
  });

  final GawenStatus status;
  final String? label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (defaultLabel, foreground, background) = switch (status) {
      GawenStatus.pending => (
        'Menunggu persetujuan',
        const Color(0xFF9A5A08),
        GawenColors.warningSoft,
      ),
      GawenStatus.active => (
        'Aktif',
        GawenColors.primaryDark,
        GawenColors.primarySoft,
      ),
      GawenStatus.approved => (
        'Disetujui',
        GawenColors.primaryDark,
        GawenColors.primarySoft,
      ),
      GawenStatus.rejected => (
        'Ditolak',
        GawenColors.error,
        GawenColors.errorSoft,
      ),
      GawenStatus.inactive => (
        'Nonaktif',
        GawenColors.muted,
        const Color(0xFFF1F2F1),
      ),
    };

    return GawenBadge(
      label: label ?? defaultLabel,
      color: foreground,
      backgroundColor: background,
      icon: icon,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}
