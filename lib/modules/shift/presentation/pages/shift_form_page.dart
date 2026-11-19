import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/widgets/app_bar.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_button.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/gawen_text_field.dart';
import '../../../../core/widgets/gawen_time_field.dart';
import '../../../../core/widgets/gawen_toast.dart';
import '../../domain/entities/shift_entity.dart';
import '../bloc/shift_bloc.dart';

class ShiftFormPage extends StatefulWidget {
  const ShiftFormPage({super.key, required this.organizationId, this.shift});

  final String organizationId;
  final ShiftEntity? shift;

  @override
  State<ShiftFormPage> createState() => _ShiftFormPageState();
}

class _ShiftFormPageState extends State<ShiftFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _capacityController;
  TimeOfDay? _start;
  TimeOfDay? _end;
  bool _active = true;

  bool get _editing => widget.shift != null;
  @override
  void initState() {
    super.initState();
    final shift = widget.shift;
    _nameController = TextEditingController(text: shift?.name);
    _capacityController = TextEditingController(
      text: '${shift?.capacity ?? 1}',
    );
    final start = _parseTime(shift?.startTime);
    final end = _parseTime(shift?.endTime);
    _start = start;
    _end = end;
    _active = shift?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocListener<ShiftBloc, ShiftState>(
    listenWhen: (previous, current) =>
        previous.mutation != current.mutation ||
        previous.mutationMessage != current.mutationMessage,
    listener: (context, state) {
      if (state.mutationMessage != null) {
        final success =
            state.mutationMessage!.startsWith('Shift berhasil') ||
            state.mutationMessage!.startsWith('Shift diaktifkan') ||
            state.mutationMessage!.startsWith('Shift dinonaktifkan');
        if (success) {
          GawenToast.success(context, message: state.mutationMessage!);
          context.pop();
        } else {
          GawenToast.error(context, message: state.mutationMessage!);
        }
      }
    },
    child: GawenPage(
      appBar: GawenAppBar(
        title: _editing ? 'Edit Shift' : 'Tambah Shift',
        isLeadingEnabled: true,
        leadingWidth: 60.0,
        height: 50,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GawenTextField(
              controller: _nameController,
              label: 'Nama Shift',
              hint: 'Masukkan nama shift',
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama shift wajib diisi'
                  : null,
            ),
            GawenTextField(
              controller: _capacityController,
              label: 'Maksimal Karyawan',
              hint: 'Masukkan jumlah maksimal karyawan',
              keyboardType: TextInputType.number,
              validator: (value) {
                final capacity = int.tryParse(value?.trim() ?? '');
                return capacity == null || capacity < 1
                    ? 'Masukkan jumlah minimal 1'
                    : null;
              },
            ),
            const SizedBox(height: GawenSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: GawenTimeField(
                    label: 'Jam Mulai',
                    value: _start,
                    onChanged: (value) => setState(() => _start = value),
                    validator: (value) =>
                        value == null ? 'Pilih jam mulai' : null,
                  ),
                ),
                const SizedBox(width: GawenSpacing.md),
                Expanded(
                  child: GawenTimeField(
                    label: 'Jam Selesai',
                    value: _end,
                    onChanged: (value) => setState(() => _end = value),
                    validator: (value) =>
                        value == null ? 'Pilih jam selesai' : null,
                  ),
                ),
              ],
            ),
            if (_start != null && _end != null) ...[
              const SizedBox(height: GawenSpacing.xl),
              _ShiftPreview(
                start: _start!,
                end: _end!,
                name: _nameController.text,
              ),
            ],
            if (_editing) ...[
              const SizedBox(height: GawenSpacing.xl),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Status Shift',
                  style: GawenTextStyles.label.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  _active
                      ? 'Shift aktif dapat digunakan untuk jadwal baru.'
                      : 'Shift nonaktif tidak dapat digunakan untuk jadwal baru.',
                  style: GawenTextStyles.caption,
                ),
                value: _active,
                onChanged: (value) => setState(() => _active = value),
              ),
            ],
            const SizedBox(height: GawenSpacing.xl),
            BlocBuilder<ShiftBloc, ShiftState>(
              builder: (context, state) => GawenPrimaryButton(
                label: _editing ? 'Simpan Perubahan' : 'Simpan Shift',
                icon: Icons.check,
                isLoading: state.isMutating,
                onPressed: state.isMutating ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  void _submit() {
    if (!_formKey.currentState!.validate() || _start == null || _end == null) {
      GawenToast.warning(context, message: 'Pilih jam mulai dan jam selesai.');
      return;
    }
    final start = _formatTime(_start!);
    final end = _formatTime(_end!);
    final capacity = int.parse(_capacityController.text.trim());
    if (_editing) {
      context.read<ShiftBloc>().add(
        ShiftUpdated(
          organizationId: widget.organizationId,
          shiftId: widget.shift!.id,
          name: _nameController.text.trim(),
          startTime: start,
          endTime: end,
          capacity: capacity,
          isActive: _active,
        ),
      );
    } else {
      context.read<ShiftBloc>().add(
        ShiftCreated(
          organizationId: widget.organizationId,
          name: _nameController.text.trim(),
          startTime: start,
          endTime: end,
          capacity: capacity,
        ),
      );
    }
  }
}

class _ShiftPreview extends StatelessWidget {
  const _ShiftPreview({
    required this.name,
    required this.start,
    required this.end,
  });

  final String name;
  final TimeOfDay start;
  final TimeOfDay end;

  IconData get _icon {
    if (start.hour < 11) return CupertinoIcons.sunrise;
    if (start.hour < 18) return CupertinoIcons.sun_max;
    return CupertinoIcons.moon;
  }

  @override
  Widget build(BuildContext context) {
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    final duration = endMinutes > startMinutes
        ? endMinutes - startMinutes
        : endMinutes + 1440 - startMinutes;
    final hours = duration ~/ 60;
    final minutes = duration % 60;
    final durationLabel = minutes == 0
        ? '$hours jam'
        : '$hours jam $minutes menit';
    final nextDay = endMinutes < startMinutes;
    return Container(
      padding: const EdgeInsets.all(GawenSpacing.lg),
      decoration: BoxDecoration(
        color: GawenColors.background,
        borderRadius: BorderRadius.circular(GawenRadius.lg),
        border: Border.all(color: GawenColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: startMinutes < 18 * 60
                  ? GawenColors.warningSoft
                  : GawenColors.infoSoft,
              borderRadius: BorderRadius.circular(GawenRadius.md),
            ),
            child: Icon(
              _icon,
              color: startMinutes < 18 * 60
                  ? GawenColors.warning
                  : GawenColors.info,
            ),
          ),
          const SizedBox(width: GawenSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.trim().isEmpty ? 'Preview Shift' : name.trim(),
                  style: GawenTextStyles.sectionTitle,
                ),
                const SizedBox(height: GawenSpacing.xs),
                Text(
                  '${_formatTime(start)} — ${_formatTime(end)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: GawenSpacing.xs),
                Text(
                  'Durasi $durationLabel${nextDay ? ' • Selesai hari berikutnya' : ''}',
                  style: GawenTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

TimeOfDay? _parseTime(String? value) {
  if (value == null) return null;
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null || hour < 0 || hour > 23) return null;
  if (minute < 0 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

String _formatTime(TimeOfDay value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
