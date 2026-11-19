import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_button.dart';

class ShiftEmptyState extends StatelessWidget {
  const ShiftEmptyState({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: GawenSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.schedule_outlined,
            size: 52,
            color: GawenColors.primary,
          ),
          const SizedBox(height: GawenSpacing.lg),
          const Text('Belum ada shift', style: GawenTextStyles.sectionTitle),
          const SizedBox(height: GawenSpacing.sm),
          const Text(
            'Buat shift kerja untuk mulai mengatur jadwal karyawan Anda.',
            textAlign: TextAlign.center,
            style: GawenTextStyles.caption,
          ),
          const SizedBox(height: GawenSpacing.lg),
          GawenPrimaryButton(
            label: 'Buat Shift Pertama',
            icon: Icons.add,
            onPressed: onCreate,
          ),
        ],
      ),
    ),
  );
}
