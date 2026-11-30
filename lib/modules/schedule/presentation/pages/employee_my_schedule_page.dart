import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/gawen_date_picker.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/gawen_empty_state.dart';
import '../../../../core/widgets/gawen_loading.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/request_error.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../../../core/widgets/main_navigation.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/my_schedule_entity.dart';
import '../bloc/my_schedule_bloc.dart';
import '../widgets/employee_schedule_card.dart';
import '../widgets/schedule_date_selector.dart';

class EmployeeMySchedulePage extends StatefulWidget {
  const EmployeeMySchedulePage({super.key});

  @override
  State<EmployeeMySchedulePage> createState() => _EmployeeMySchedulePageState();
}

class _EmployeeMySchedulePageState extends State<EmployeeMySchedulePage> {
  late DateTime _selectedDate;
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _weekStart = _startOfWeek(_selectedDate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadWeek();
    });
  }

  void _loadWeek() {
    context.read<MyScheduleBloc>().add(
      MyScheduleLoadRequested(
        startDate: GawenDateFormatter.apiDate(_weekStart),
        endDate: GawenDateFormatter.apiDate(
          _weekStart.add(const Duration(days: 6)),
        ),
      ),
    );
  }

  void _changeWeek(int weeks) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: weeks * 7));
      _weekStart = _startOfWeek(_selectedDate);
    });
    context.read<MyScheduleBloc>().add(
      MyScheduleDateRangeChanged(
        startDate: GawenDateFormatter.apiDate(_weekStart),
        endDate: GawenDateFormatter.apiDate(
          _weekStart.add(const Duration(days: 6)),
        ),
      ),
    );
  }

  void _selectDate(DateTime date) {
    final selectedDate = DateTime(date.year, date.month, date.day);
    final nextWeekStart = _startOfWeek(selectedDate);
    final changedWeek = !_sameDay(nextWeekStart, _weekStart);
    setState(() {
      _selectedDate = selectedDate;
      _weekStart = nextWeekStart;
    });
    if (changedWeek) {
      context.read<MyScheduleBloc>().add(
        MyScheduleDateRangeChanged(
          startDate: GawenDateFormatter.apiDate(_weekStart),
          endDate: GawenDateFormatter.apiDate(
            _weekStart.add(const Duration(days: 6)),
          ),
        ),
      );
    }
  }

  Future<void> _selectDateFromPicker() async {
    final date = await showGawenDatePicker(context, initialDate: _selectedDate);
    if (date == null || !mounted) return;
    _selectDate(date);
  }

  Future<void> _refresh() async {
    final bloc = context.read<MyScheduleBloc>();
    final requestFinished = bloc.stream.firstWhere(
      (state) =>
          !state.isRefreshing &&
          state.loadStatus != MyScheduleLoadStatus.loading,
    );
    bloc.add(const MyScheduleRefreshRequested());
    await requestFinished;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    return GawenPage(
      appBar: const GawenAppBar(
        title: 'Jadwal Saya',
        subtitle: 'Lihat jadwal kerja kamu',
      ),
      bottomNavigationBar: MainNavigation(
        isOwner: auth.isOwner,
        currentPath: AppRoutes.schedule,
      ),
      scrollable: false,
      padding: const EdgeInsets.symmetric(
        horizontal: GawenSpacing.pageHorizontal,
      ),
      child: BlocBuilder<MyScheduleBloc, MyScheduleState>(
        builder: (context, state) {
          final selectedSchedules =
              state.schedules
                  .where(
                    (schedule) => _sameDay(schedule.workDate, _selectedDate),
                  )
                  .toList()
                ..sort(
                  (first, second) => first.startsAt.compareTo(second.startsAt),
                );
          final scheduledDates = state.schedules
              .map((schedule) => GawenDateFormatter.apiDate(schedule.workDate))
              .toSet();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ScheduleDateSelector(
                date: _selectedDate,
                daysWithAssignments: scheduledDates,
                onSelect: _selectDateFromPicker,
                onDateSelected: _selectDate,
                onPrevious: () => _changeWeek(-1),
                onNext: () => _changeWeek(1),
              ),
              const SizedBox(height: GawenSpacing.lg),
              _SelectedDateSummary(
                date: _selectedDate,
                schedules: selectedSchedules,
              ),
              const SizedBox(height: GawenSpacing.lg),
              if (state.loadStatus == MyScheduleLoadStatus.error &&
                  state.schedules.isNotEmpty)
                GawenRequestError(
                  message: state.loadMessage ?? 'Jadwal gagal dimuat.',
                  onRetry: _loadWeek,
                  retryLabel: 'Coba Lagi',
                ),
              if (state.loadStatus == MyScheduleLoadStatus.loading &&
                  state.schedules.isEmpty)
                const Expanded(
                  child: Center(child: GawenLoading(message: 'Memuat jadwal')),
                )
              else if (state.loadStatus == MyScheduleLoadStatus.error &&
                  state.schedules.isEmpty)
                Expanded(
                  child: SingleChildScrollView(
                    child: GawenEmptyState(
                      title: 'Gagal memuat jadwal',
                      description:
                          'Terjadi kendala saat mengambil jadwal kerja.',
                      icon: CupertinoIcons.exclamationmark_circle,
                      actionLabel: 'Coba Lagi',
                      onAction: _loadWeek,
                    ),
                  ),
                )
              else if (selectedSchedules.isEmpty)
                const Expanded(
                  child: SingleChildScrollView(
                    child: GawenEmptyState(
                      title: 'Belum ada jadwal kerja',
                      description:
                          'Belum ada jadwal yang tersedia untuk tanggal ini.',
                      icon: CupertinoIcons.calendar_badge_minus,
                    ),
                  ),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: GawenSpacing.md),
                      itemCount: selectedSchedules.length,
                      itemBuilder: (context, index) {
                        final schedule = selectedSchedules[index];
                        return EmployeeScheduleCard(
                          schedule: schedule,
                          onTap: () => context.push(
                            AppRoutes.myScheduleDetailPath(schedule.id),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              if (state.isRefreshing)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: GawenColors.primary,
                  backgroundColor: GawenColors.primarySoft,
                ),
            ],
          );
        },
      ),
    );
  }

  DateTime _startOfWeek(DateTime date) =>
      DateTime(date.year, date.month, date.day - date.weekday + 1);

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

class _SelectedDateSummary extends StatelessWidget {
  const _SelectedDateSummary({required this.date, required this.schedules});

  final DateTime date;
  final List<MyScheduleEntity> schedules;

  @override
  Widget build(BuildContext context) {
    final duration = schedules.fold<int>(
      0,
      (total, schedule) => total + schedule.durationMinutes,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GawenSectionTitle(
                '${GawenDateFormatter.weekday(date)}, ${date.day} ${GawenDateFormatter.month(date)} ${date.year}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, height: 1.25),
              ),
              const SizedBox(height: GawenSpacing.xs),
              GawenCaption(
                '${schedules.length} Shift Terjadwal'
                ' • Total ${_formatDuration(duration)} Kerja',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(width: GawenSpacing.sm),
        GawenCaption(
          '${schedules.length} Shift',
          style: const TextStyle(
            color: GawenColors.muted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours == 0) return '$remainingMinutes Menit';
    if (remainingMinutes == 0) return '$hours Jam';
    return '$hours Jam $remainingMinutes Menit';
  }
}
