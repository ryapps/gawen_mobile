import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

class ScheduleEmptyState extends StatelessWidget {
  const ScheduleEmptyState({required this.onCreate, super.key});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: GawenColors.primarySoft,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(
          Icons.event_available_outlined,
          size: 36,
          color: GawenColors.primary,
        ),
      ),
      const SizedBox(height: 12),
      const Text(
        'Hari ini masih kosong',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      const Text(
        'Belum ada jadwal untuk tanggal ini. Yuk, atur shift agar tim siap bekerja',
        textAlign: TextAlign.center,
        style: TextStyle(color: GawenColors.muted),
      ),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: onCreate,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          foregroundColor: GawenColors.primary,
          side: const BorderSide(color: GawenColors.border),
          backgroundColor: Colors.white,
        ),
        icon: const Icon(CupertinoIcons.add),
        label: const Text('Buat jadwal pertama'),
      ),
    ],
  );
}
