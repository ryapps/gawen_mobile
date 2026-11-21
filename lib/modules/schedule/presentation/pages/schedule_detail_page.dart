import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_widgets.dart';
import '../bloc/schedule_bloc.dart';
import '../../../../core/router/route_names.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../domain/entities/schedule_entity.dart';
import '../widgets/schedule_employee_avatar.dart';

class ScheduleDetailPage extends StatelessWidget {
  const ScheduleDetailPage({required this.assignmentId, this.group, super.key});

  final String assignmentId;
  final List<ScheduleEntity>? group;

  @override
  Widget build(BuildContext context) {
    if (group != null && group!.isNotEmpty) {
      return _Content(group: group!);
    }
    return BlocBuilder<ScheduleBloc, ScheduleState>(
      builder: (context, state) {
        if (state.detailStatus == ScheduleDetailStatus.initial) {
          context.read<ScheduleBloc>().add(
            ScheduleDetailRequested(assignmentId),
          );
        }
        if (state.detailStatus == ScheduleDetailStatus.loading) {
          return const GawenPage(
            appBar: null,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.selectedSchedule != null) {
          return _Content(group: [state.selectedSchedule!]);
        }
        return GawenPage(
          appBar: AppBar(title: const Text('Detail jadwal')),
          child: RequestError(
            message: state.message ?? 'Detail jadwal gagal dimuat.',
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.group});

  final List<ScheduleEntity> group;

  @override
  Widget build(BuildContext context) {
    final first = group.first;
    return GawenPage(
      appBar: AppBar(title: const Text('Detail jadwal')),
      scrollable: false,
      child: ListView(
        children: [
          Text(
            first.shift?.name ?? 'Shift',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => context.push(
                AppRoutes.scheduleEditPath(first.id),
                extra: first,
              ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${GawenTimeFormatter.format24Hour(first.startTime)} – '
            '${GawenTimeFormatter.format24Hour(first.endTime)}',
            style: const TextStyle(
              color: GawenColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${first.durationMinutes ~/ 60} jam${first.crossesMidnight ? ' • Hari berikutnya' : ''}',
            style: const TextStyle(color: GawenColors.muted),
          ),
          if (first.capacitySummary != null) ...[
            const SizedBox(height: 8),
            Text(
              '${first.capacitySummary!.filled} / '
              '${first.capacitySummary!.capacity} karyawan • '
              '${first.capacitySummary!.isFull ? 'Kapasitas penuh' : '${first.capacitySummary!.remaining} slot tersedia'}',
              style: const TextStyle(
                color: GawenColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Karyawan bertugas',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...group.map(
            (schedule) => Card(
              child: ListTile(
                leading: ScheduleEmployeeAvatar(
                  employee: schedule.employee,
                  radius: 20,
                ),
                title: Text(schedule.employee.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Assignment: ${schedule.id}'),
                    if (schedule.notes?.isNotEmpty == true)
                      Text('Catatan: ${schedule.notes}'),
                  ],
                ),
                trailing: IconButton(
                  tooltip: 'Hapus jadwal',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, schedule),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, ScheduleEntity schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text('Jadwal ${schedule.employee.name} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<ScheduleBloc>().add(ScheduleDeleteRequested(schedule.id));
    Navigator.pop(context);
  }
}
