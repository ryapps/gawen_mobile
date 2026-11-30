import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_card.dart';

class EmployeeScheduleDetailSkeleton extends StatelessWidget {
  const EmployeeScheduleDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      GawenCard(
        padding: const EdgeInsets.all(GawenSpacing.md),
        borderRadius: GawenRadius.lg,
        child: Column(
          children: [
            const Row(
              children: [
                _SkeletonBlock(width: 40, height: 40, radius: GawenRadius.md),
                SizedBox(width: GawenSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SkeletonBlock(width: 140, height: 18),
                      SizedBox(height: GawenSpacing.sm),
                      _SkeletonBlock(width: 170, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: GawenSpacing.lg),
            const _SkeletonBlock(width: double.infinity, height: 120),
          ],
        ),
      ),
      const SizedBox(height: GawenSpacing.lg),
      const _SkeletonBlock(width: 180, height: 22),
      const SizedBox(height: GawenSpacing.sm),
      GawenCard(
        padding: const EdgeInsets.all(GawenSpacing.md),
        borderRadius: GawenRadius.lg,
        child: const Column(
          children: [
            _SkeletonBlock(width: double.infinity, height: 42),
            SizedBox(height: GawenSpacing.md),
            _SkeletonBlock(width: double.infinity, height: 42),
            SizedBox(height: GawenSpacing.md),
            _SkeletonBlock(width: double.infinity, height: 42),
          ],
        ),
      ),
    ],
  );
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    this.radius = GawenRadius.sm,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: GawenColors.border,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
