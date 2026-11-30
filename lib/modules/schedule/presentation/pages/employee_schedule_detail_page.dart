import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/gawen_button.dart';
import '../../../../core/widgets/gawen_empty_state.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/gawen_toast.dart';
import '../../domain/entities/my_schedule_entity.dart';
import '../bloc/my_schedule_bloc.dart';
import '../widgets/employee_owner_note_card.dart';
import '../widgets/employee_schedule_detail_skeleton.dart';
import '../widgets/employee_schedule_information_section.dart';
import '../widgets/employee_shift_overview_card.dart';
import '../widgets/schedule_coworkers_section.dart';

class EmployeeScheduleDetailPage extends StatefulWidget {
  const EmployeeScheduleDetailPage({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  State<EmployeeScheduleDetailPage> createState() =>
      _EmployeeScheduleDetailPageState();
}

class _EmployeeScheduleDetailPageState
    extends State<EmployeeScheduleDetailPage> {
  String? _requestedAssignmentId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _requestDetail();
    });
  }

  @override
  void didUpdateWidget(covariant EmployeeScheduleDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assignmentId != widget.assignmentId) _requestDetail();
  }

  void _requestDetail({bool force = false}) {
    if (!force && _requestedAssignmentId == widget.assignmentId) return;
    _requestedAssignmentId = widget.assignmentId;
    context.read<MyScheduleBloc>().add(
      MyScheduleDetailRequested(widget.assignmentId),
    );
  }

  @override
  Widget build(BuildContext context) => GawenPage(
    appBar: const GawenAppBar(title: 'Detail Jadwal', isLeadingEnabled: true),
    bottomNavigationBar: _buildBottomAction(context),
    padding: const EdgeInsets.symmetric(
      horizontal: GawenSpacing.pageHorizontal,
      vertical: 0,
    ),
    child: BlocBuilder<MyScheduleBloc, MyScheduleState>(
      builder: (context, state) {
        final schedule = state.selectedSchedule;
        final isCurrentSchedule = schedule?.id == widget.assignmentId;

        return switch (state.detailStatus) {
          MyScheduleDetailStatus.initial || MyScheduleDetailStatus.loading =>
            const EmployeeScheduleDetailSkeleton(),
          MyScheduleDetailStatus.error => GawenEmptyState(
            title: 'Gagal memuat jadwal',
            description:
                state.detailMessage ?? 'Terjadi kendala saat mengambil jadwal.',
            icon: CupertinoIcons.exclamationmark_circle,
            actionLabel: 'Coba Lagi',
            onAction: () => _requestDetail(force: true),
          ),
          MyScheduleDetailStatus.loaded =>
            !isCurrentSchedule
                ? const GawenEmptyState(
                    title: 'Jadwal tidak ditemukan',
                    description: 'Data jadwal ini tidak tersedia.',
                    icon: CupertinoIcons.calendar_badge_minus,
                  )
                : _buildScheduleDetails(schedule!),
        };
      },
    ),
  );

  Widget? _buildBottomAction(BuildContext context) {
    final state = context.watch<MyScheduleBloc>().state;
    final hasLoadedSchedule =
        state.detailStatus == MyScheduleDetailStatus.loaded &&
        state.selectedSchedule?.id == widget.assignmentId;

    if (!hasLoadedSchedule) return null;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          GawenSpacing.pageHorizontal,
          GawenSpacing.md,
          GawenSpacing.pageHorizontal,
          GawenSpacing.md,
        ),
        child: GawenPrimaryButton(
          label: 'Pasang Pengingat Jadwal',
          icon: CupertinoIcons.bell,
          onPressed: () => GawenToast.info(
            context,
            title: 'Pengingat belum tersedia',
            message: 'Fitur pengingat jadwal belum tersedia di aplikasi.',
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleDetails(MyScheduleEntity schedule) {
    final note = schedule.notes?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EmployeeShiftOverviewCard(schedule: schedule),
        const SizedBox(height: GawenSpacing.lg),
        EmployeeScheduleInformationSection(schedule: schedule),
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(height: GawenSpacing.lg),
          EmployeeOwnerNoteCard(note: note),
        ],
        const SizedBox(height: GawenSpacing.lg),
        ScheduleCoworkersSection(coworkers: schedule.coworkers),
      ],
    );
  }
}
