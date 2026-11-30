import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_text.dart';

class EmployeeOwnerNoteCard extends StatelessWidget {
  const EmployeeOwnerNoteCard({super.key, required this.note});

  final String note;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(GawenSpacing.md),
    decoration: BoxDecoration(
      color: GawenColors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(GawenRadius.lg),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              CupertinoIcons.chat_bubble_text,
              color: GawenColors.primaryDark,
              size: 20,
            ),
            SizedBox(width: GawenSpacing.sm),
            Expanded(
              child: GawenSectionTitle(
                'Catatan dari Owner',
                style: TextStyle(color: GawenColors.primaryDark, fontSize: 15),
              ),
            ),
          ],
        ),
        const SizedBox(height: GawenSpacing.sm),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(left: GawenSpacing.md),
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: GawenColors.primary)),
          ),
          child: GawenBodyText(note),
        ),
      ],
    ),
  );
}
