import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class ScheduleEmptyState extends StatelessWidget {
  const ScheduleEmptyState({required this.onCreate, super.key});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Icon(
            Icons.event_available_outlined,
            size: 48,
            color: GawenColors.muted,
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada jadwal',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Buat jadwal untuk menugaskan karyawan ke shift.',
            textAlign: TextAlign.center,
            style: TextStyle(color: GawenColors.muted),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add),
            label: const Text('Buat jadwal'),
          ),
        ],
      ),
    ),
  );
}
