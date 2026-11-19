import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/widgets/app_bar.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_button.dart';
import '../../../../core/widgets/gawen_loading.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/request_error.dart';
import '../../../../core/widgets/gawen_toast.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/shift_entity.dart';
import '../bloc/shift_bloc.dart';
import '../widgets/shift_card.dart';
import '../widgets/shift_empty_state.dart';

class ShiftsPage extends StatefulWidget {
  const ShiftsPage({super.key});

  @override
  State<ShiftsPage> createState() => _ShiftsPageState();
}

class _ShiftsPageState extends State<ShiftsPage> {
  String? _requestedOrganizationId;

  @override
  void initState() {
    super.initState();
    _requestShifts();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.organizationId != current.organizationId,
        listener: (context, state) => _requestShifts(),
      ),
      BlocListener<ShiftBloc, ShiftState>(
        listenWhen: (previous, current) =>
            previous.mutationMessage != current.mutationMessage,
        listener: (context, state) {
          if (state.mutationMessage == null) return;
          final success =
              state.mutationMessage!.startsWith('Shift berhasil') ||
              state.mutationMessage!.contains('diaktifkan') ||
              state.mutationMessage!.contains('dinonaktifkan');
          if (success) {
            GawenToast.success(context, message: state.mutationMessage!);
          } else {
            GawenToast.error(context, message: state.mutationMessage!);
          }
        },
      ),
    ],
    child: GawenPage(
      appBar: GawenAppBar(
        isLeadingEnabled: true,
        leadingWidth: 60.0,
        height: 50.0,
      ),
      safeArea: true,
      scrollable: false,
      child: BlocBuilder<ShiftBloc, ShiftState>(
        builder: (context, state) {
          if (state.listStatus == ShiftListStatus.loading) {
            return const GawenLoading();
          }
          if (state.listStatus == ShiftListStatus.failure) {
            return GawenRequestError(
              message: state.message ?? 'Gagal memuat shift.',
              onRetry: _reload,
            );
          }
          if (state.shifts.isEmpty) {
            return ShiftEmptyState(onCreate: _addShift);
          }
          final active = state.shifts.where((shift) => shift.isActive).toList();
          final inactive = state.shifts
              .where((shift) => !shift.isActive)
              .toList();
          return ListView(
            children: [
              Text('Kelola shift kerja', style: GawenTextStyles.title),
              const SizedBox(height: GawenSpacing.md),
              const Text(
                'Atur jam kerja dan shift untuk operasional usaha Anda.',
                style: GawenTextStyles.caption,
              ),
              const SizedBox(height: GawenSpacing.lg),
              GawenPrimaryButton(
                label: 'Tambah Shift',
                icon: Icons.add,
                onPressed: _addShift,
              ),
              const SizedBox(height: GawenSpacing.xl),
              if (active.isNotEmpty) ...[
                _SectionLabel(title: 'Shift Aktif', count: active.length),
                const SizedBox(height: GawenSpacing.md),
                ...active.map(_card),
              ],
              if (inactive.isNotEmpty) ...[
                if (active.isNotEmpty) const SizedBox(height: GawenSpacing.xl),
                _SectionLabel(title: 'Shift Nonaktif', count: inactive.length),
                const SizedBox(height: GawenSpacing.sm),
                ...inactive.map(_card),
              ],
            ],
          );
        },
      ),
    ),
  );

  Widget _card(ShiftEntity shift) => Padding(
    padding: const EdgeInsets.only(bottom: GawenSpacing.md),
    child: ShiftCard(
      shift: shift,
      onEdit: () => _editShift(shift),
      onToggle: () => _toggle(shift),
      onDelete: () => _delete(shift),
    ),
  );

  void _reload() {
    _requestedOrganizationId = null;
    _requestShifts();
  }

  void _requestShifts() {
    final organizationId = context.read<AuthBloc>().state.organizationId;
    if (organizationId == null || organizationId == _requestedOrganizationId) {
      return;
    }
    _requestedOrganizationId = organizationId;
    context.read<ShiftBloc>().add(ShiftsRequested(organizationId));
  }

  Future<void> _addShift() async {
    await context.push(AppRoutes.shiftCreate);
    if (mounted) _reload();
  }

  Future<void> _editShift(ShiftEntity shift) async {
    await context.push(AppRoutes.shiftEditPath(shift.id), extra: shift);
    if (mounted) _reload();
  }

  void _toggle(ShiftEntity shift) {
    final id = context.read<AuthBloc>().state.organizationId;
    if (id != null) {
      context.read<ShiftBloc>().add(
        ShiftStatusToggled(organizationId: id, shift: shift),
      );
    }
  }

  Future<void> _delete(ShiftEntity shift) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Shift?'),
        content: Text('${shift.name} akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: GawenColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final id = context.read<AuthBloc>().state.organizationId;
    if (id != null) {
      context.read<ShiftBloc>().add(
        ShiftDeleted(organizationId: id, shiftId: shift.id),
      );
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        title,
        style: const TextStyle(
          color: GawenColors.muted,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
      const SizedBox(width: GawenSpacing.sm),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: GawenColors.primarySoft,
          borderRadius: BorderRadius.circular(GawenRadius.pill),
        ),
        child: Text(
          '$count',
          style: GawenTextStyles.label.copyWith(
            color: GawenColors.primary,
            fontSize: 11,
          ),
        ),
      ),
    ],
  );
}
