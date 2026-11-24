import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../../core/widgets/gawen_widgets.dart';
import '../bloc/schedule_bloc.dart';
import '../../domain/entities/schedule_entity.dart';
import '../widgets/schedule_employee_avatar.dart';
import '../widgets/schedule_shift_period_icon.dart';
import '../widgets/schedule_status_badge.dart';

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
    final summary = first.capacitySummary;
    return GawenPage(
      appBar: GawenAppBar(
        title: 'Detail jadwal',
        isLeadingEnabled: true,
        leadingWidth: 60,
      ),
      padding: EdgeInsets.symmetric(horizontal: GawenSpacing.pageHorizontal),
      scrollable: false,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _edit(context, group),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit jadwal'),
            ),
          ),
        ),
      ),
      child: ListView(
        children: [
          _ShiftSummaryCard(schedule: first),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'Karyawan bertugas',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 6),
              Text(
                '${group.length}'
                '${summary == null ? '' : '/${summary.capacity}'}',
                style: GawenTextStyles.caption,
              ),
              const Spacer(),
              if (first.shiftId != null)
                TextButton(
                  onPressed: () => context.push(
                    AppRoutes.scheduleManagePath(
                      GawenDateFormatter.apiDate(first.workDate),
                      shiftId: first.shiftId!,
                    ),
                    extra: group,
                  ),
                  style: TextButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Kelola'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < group.length; index++) ...[
            _AssignedEmployeeRow(schedule: group[index]),
            SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          Text('Catatan shift', style: TextStyle(fontWeight: FontWeight.w800)),
          SizedBox(height: 10),
          TextFormField(
            key: const ValueKey('schedule-notes'),
            initialValue: first.notes ?? '',
            readOnly: true,
            minLines: 2,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Belum ada catatan shift.',
              hintStyle: GawenTextStyles.caption,
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _delete(context, group),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('Hapus jadwal'),
            style: OutlinedButton.styleFrom(
              foregroundColor: GawenColors.error,
              side: const BorderSide(color: Color(0xFFE9BDBD)),
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _edit(BuildContext context, List<ScheduleEntity> schedules) {
    final first = schedules.first;
    context.push(AppRoutes.scheduleEditPath(first.id), extra: schedules);
  }

  Future<void> _delete(
    BuildContext context,
    List<ScheduleEntity> schedules,
  ) async {
    if (schedules.isEmpty) return;
    final schedule = schedules.first;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text(
          'Semua ${schedules.length} jadwal karyawan pada shift '
          '${schedule.shift?.name ?? 'ini'} akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: GawenColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<ScheduleBloc>().add(
      ScheduleBulkDeleteRequested(
        schedules.map((item) => item.id).toList(growable: false),
      ),
    );
    Navigator.pop(context);
  }
}

class _ShiftSummaryCard extends StatelessWidget {
  const _ShiftSummaryCard({required this.schedule});

  final ScheduleEntity schedule;

  @override
  Widget build(BuildContext context) {
    final shift = schedule.shift;
    return GawenCard(
      padding: const EdgeInsets.all(GawenSpacing.lg),
      child: Column(
        children: [
          ScheduleShiftPeriodIcon(
            startTime: schedule.startTime,
            iconSize: 28,
            containerSize: 52,
          ),
          const SizedBox(height: 8),
          ScheduleStatusBadge(status: schedule.status),
          const SizedBox(height: 8),
          Text(
            shift?.name ?? 'Shift',
            style: GawenTextStyles.sectionTitle.copyWith(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 3),
          Text(
            GawenDateFormatter.longDate(schedule.workDate),
            style: GawenTextStyles.caption,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 0.5, color: GawenColors.border),
          ),
          Row(
            children: [
              Expanded(
                child: _TimeValue(label: 'Mulai', value: schedule.startTime),
              ),
              Container(width: 1, height: 42, color: GawenColors.border),
              Expanded(
                child: _TimeValue(label: 'Selesai', value: schedule.endTime),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.schedule_outlined,
                size: 13,
                color: GawenColors.muted,
              ),
              const SizedBox(width: 4),
              Text(
                shift?.formattedDuration ??
                    '${schedule.durationMinutes ~/ 60} jam',
                style: GawenTextStyles.caption.copyWith(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeValue extends StatelessWidget {
  const _TimeValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(label, style: GawenTextStyles.caption.copyWith(fontSize: 10)),
      const SizedBox(height: 3),
      Text(
        GawenTimeFormatter.format24Hour(value),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
    ],
  );
}

class _AssignedEmployeeRow extends StatelessWidget {
  const _AssignedEmployeeRow({required this.schedule});

  final ScheduleEntity schedule;

  @override
  Widget build(BuildContext context) => GawenCard(
    padding: const EdgeInsets.all(GawenSpacing.md),
    child: Row(
      children: [
        ScheduleEmployeeAvatar(employee: schedule.employee, radius: 16),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                schedule.employee.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (schedule.employee.position?.trim().isNotEmpty ?? false)
                Text(
                  schedule.employee.position!,
                  style: GawenTextStyles.caption.copyWith(fontSize: 12),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
