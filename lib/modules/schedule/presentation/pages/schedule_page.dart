import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/utils/gawen_date_picker.dart';
import '../../../../core/widgets/gawen_widgets.dart';
import '../../../../core/widgets/main_navigation.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../employee/domain/entities/employee_entity.dart';
import '../../../employee/presentation/bloc/employee_bloc.dart';
import '../../../shift/domain/entities/shift_entity.dart';
import '../../../shift/presentation/bloc/shift_bloc.dart';
import '../../domain/entities/schedule_entity.dart';
import '../bloc/schedule_bloc.dart';
import '../widgets/schedule_card.dart';
import '../widgets/schedule_date_selector.dart';
import '../widgets/schedule_empty_state.dart';
import '../widgets/schedule_grouped_header.dart';
import '../widgets/schedule_summary.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  DateTime _selectedDate = DateTime.now();
  ScheduleStatusFilter _selectedFilter = ScheduleStatusFilter.all;
  String get _date => _selectedDate.toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final auth = context.read<AuthBloc>().state;
    if (auth.organizationId == null) return;
    final weekStart = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday - 1),
    );
    final weekEnd = weekStart.add(const Duration(days: 6));
    context.read<ScheduleBloc>()
      ..add(
        ScheduleLoadRequested(
          startDate: _dateKey(weekStart),
          endDate: _dateKey(weekEnd),
        ),
      )
      ..add(UnscheduledEmployeesRequested(_date));
    context.read<ShiftBloc>().add(ShiftsRequested(auth.organizationId!));
    context.read<EmployeeBloc>().add(
      const ManagedEmployeesRequested(status: EmployeeEmploymentStatus.active),
    );
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<void> _selectDate() async {
    final date = await showGawenDatePicker(context, initialDate: _selectedDate);
    if (date == null || !mounted) return;
    setState(() => _selectedDate = date);
    _load();
  }

  @override
  Widget build(BuildContext context) => GawenPage(
    appBar: GawenAppBar(
      title: 'Jadwal kerja',
      subtitle: 'Atur jadwal kerja tim Anda dengan mudah.',
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton.icon(
            label: const Text('Kelola shift'),
            icon: const Icon(CupertinoIcons.shift, size: 18),
            onPressed: () => context.push(AppRoutes.shifts),
            style: TextButton.styleFrom(
              backgroundColor: GawenColors.primary,
              foregroundColor: GawenColors.background,
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      height: 60,
    ),
    bottomNavigationBar: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: FilledButton.icon(
            onPressed: _openCreate,
            icon: const Icon(Icons.add),
            label: const Text('Buat jadwal'),
          ),
        ),
        MainNavigation(
          isOwner: context.watch<AuthBloc>().state.isOwner,
          currentPath: AppRoutes.schedule,
        ),
      ],
    ),
    scrollable: false,
    child: BlocListener<ScheduleBloc, ScheduleState>(
      listenWhen: (previous, current) =>
          previous.operationMessage != current.operationMessage &&
          current.operationMessage != null,
      listener: (context, state) {
        if (state.operationStatus == ScheduleOperationStatus.success) {
          GawenToast.success(context, message: state.operationMessage!);
          _load();
        } else if (state.operationStatus == ScheduleOperationStatus.failure) {
          GawenToast.error(context, message: state.operationMessage!);
          _load();
        }
      },
      child: _body(context.watch<AuthBloc>().state.isOwner),
    ),
  );

  Widget _body(bool isOwner) {
    final shifts = context.watch<ShiftBloc>().state.shifts;
    if (!isOwner) {
      return const Center(
        child: Text('Jadwal pribadi akan tersedia pada tahap berikutnya.'),
      );
    }
    return BlocBuilder<ScheduleBloc, ScheduleState>(
      builder: (context, state) {
        if (state.loadStatus == ScheduleLoadStatus.loading &&
            state.schedules.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.loadStatus == ScheduleLoadStatus.failure &&
            state.schedules.isEmpty) {
          return RequestError(message: state.message ?? 'Jadwal gagal dimuat.');
        }
        return RefreshIndicator(
          onRefresh: () async => _load(),
          child: ListView(
            children: [
              ScheduleDateSelector(
                date: _selectedDate,
                daysWithAssignments: state.capacitySummaries
                    .where((summary) => summary.filled > 0)
                    .map((summary) => summary.workDate)
                    .toSet(),
                onSelect: _selectDate,
                onDateSelected: (date) {
                  setState(() => _selectedDate = date);
                  _load();
                },
                onPrevious: () => _changeDate(-7),
                onNext: () => _changeDate(7),
              ),
              const SizedBox(height: 16),
              ScheduleSummary(
                state: ScheduleStateData(
                  schedules: _schedulesForSelectedDate(state.schedules),
                  remainingSlots: state.capacitySummaries
                      .where(
                        (summary) =>
                            summary.workDate == _date && summary.filled > 0,
                      )
                      .fold(0, (total, summary) => total + summary.remaining),
                ),
              ),
              const SizedBox(height: 20),
              ScheduleGroupedHeader(
                date: _selectedDate,
                shiftCount: state.capacitySummaries
                    .where(
                      (summary) =>
                          summary.workDate == _date && summary.filled > 0,
                    )
                    .length,
                selectedFilter: _selectedFilter,
                onFilterChanged: (filter) {
                  setState(() => _selectedFilter = filter);
                },
              ),
              const SizedBox(height: 14),
              if (_schedulesForSelectedDate(state.schedules).isEmpty)
                ScheduleEmptyState(onCreate: _openCreate)
              else if (_selectedFilter != ScheduleStatusFilter.all &&
                  _filteredSchedules(
                    _schedulesForSelectedDate(state.schedules),
                  ).isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 36),
                  child: Center(
                    child: Text(
                      'Tidak ada jadwal pada filter ini.',
                      style: TextStyle(color: GawenColors.muted),
                    ),
                  ),
                )
              else if (_filteredSchedules(
                _schedulesForSelectedDate(state.schedules),
              ).isEmpty)
                ..._groupedCards(const [], state.capacitySummaries, shifts)
              else
                ..._groupedCards(
                  _filteredSchedules(
                    _schedulesForSelectedDate(state.schedules),
                  ),
                  state.capacitySummaries,
                  shifts,
                ),
            ],
          ),
        );
      },
    );
  }

  List<ScheduleEntity> _schedulesForSelectedDate(
    List<ScheduleEntity> schedules,
  ) => schedules
      .where((schedule) => _dateKey(schedule.workDate) == _date)
      .toList(growable: false);

  void _changeDate(int days) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));
    _load();
  }

  List<Widget> _groupedCards(
    List<ScheduleEntity> schedules,
    List<ScheduleCapacitySummary> summaries,
    List<ShiftEntity> shifts,
  ) {
    final groups = <String, List<ScheduleEntity>>{};
    for (final schedule in schedules) {
      groups
          .putIfAbsent(schedule.shiftId ?? schedule.id, () => [])
          .add(schedule);
    }
    final daySummaries =
        summaries.where((summary) => summary.workDate == _date).toList()
          ..sort((first, second) {
            final firstShift = _shiftById(shifts, first.shiftId);
            final secondShift = _shiftById(shifts, second.shiftId);
            return (firstShift?.startTime ?? '').compareTo(
              secondShift?.startTime ?? '',
            );
          });
    final cards = <Widget>[];
    for (final summary in daySummaries) {
      final group = groups.remove(summary.shiftId) ?? const <ScheduleEntity>[];
      if (group.isEmpty) continue;
      final shift = _shiftById(shifts, summary.shiftId);
      if (shift == null) continue;
      cards.add(
        ScheduleCard(
          schedules: group,
          shift: shift,
          capacitySummary: summary,
          onTap: () => context.push(
            AppRoutes.scheduleDetailPath(group.first.id),
            extra: group,
          ),
          onDelete: _confirmDelete,
        ),
      );
    }
    for (final group in groups.values) {
      if (group.isEmpty) continue;
      cards.add(
        ScheduleCard(
          schedules: group,
          shift: group.first.shift,
          capacitySummary: group.first.capacitySummary,
          onTap: () => context.push(
            AppRoutes.scheduleDetailPath(group.first.id),
            extra: group,
          ),
          onDelete: _confirmDelete,
        ),
      );
    }
    return cards;
  }

  ShiftEntity? _shiftById(List<ShiftEntity> shifts, String id) {
    for (final shift in shifts) {
      if (shift.id == id) return shift;
    }
    return null;
  }

  List<ScheduleEntity> _filteredSchedules(List<ScheduleEntity> schedules) {
    final status = switch (_selectedFilter) {
      ScheduleStatusFilter.all => null,
      ScheduleStatusFilter.published => ScheduleStatus.published,
      ScheduleStatusFilter.draft => ScheduleStatus.draft,
      ScheduleStatusFilter.cancelled => ScheduleStatus.cancelled,
    };
    if (status == null) return schedules;
    return schedules
        .where((schedule) => schedule.status == status)
        .toList(growable: false);
  }

  Future<void> _openCreate() async {
    final shifts = context
        .read<ShiftBloc>()
        .state
        .shifts
        .where((shift) => shift.isActive)
        .toList(growable: false);
    final employees = context
        .read<EmployeeBloc>()
        .state
        .managedEmployees
        .where((employee) => employee.status == EmployeeEmploymentStatus.active)
        .toList(growable: false);
    if (!mounted || shifts.isEmpty || employees.isEmpty) {
      if (mounted) {
        GawenToast.error(
          context,
          message: shifts.isEmpty
              ? 'Buat shift aktif terlebih dahulu.'
              : 'Semua karyawan sudah dijadwalkan pada tanggal ini.',
        );
      }
      return;
    }
    if (!mounted) return;
    context.push(AppRoutes.scheduleCreatePath(_date));
  }

  Future<void> _confirmDelete(List<ScheduleEntity> schedules) async {
    if (schedules.isEmpty) return;
    final schedule = schedules.first;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<ScheduleBloc>().add(
        ScheduleBulkDeleteRequested(
          schedules.map((item) => item.id).toList(growable: false),
        ),
      );
    }
  }
}
