import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../../core/utils/gawen_date_picker.dart';
import '../../../../core/widgets/gawen_dropdown_menu.dart';
import '../../../../core/widgets/gawen_text.dart';
import '../../../employee/domain/entities/employee_entity.dart';
import '../../../shift/domain/entities/shift_entity.dart';
import '../../domain/entities/schedule_entity.dart';
import '../bloc/schedule_bloc.dart';
import 'employee_selection_sheet.dart';

class ScheduleForm extends StatefulWidget {
  const ScheduleForm({
    required this.shifts,
    required this.employees,
    required this.selectedDate,
    required this.capacitySummaries,
    this.editingSchedules = const [],
    this.schedule,
    this.schedules = const [],
    this.initialShiftId,
    super.key,
  });

  final List<ShiftEntity> shifts;
  final List<EmployeeEntity> employees;
  final String selectedDate;
  final List<ScheduleCapacitySummary> capacitySummaries;
  final List<ScheduleEntity> editingSchedules;
  final ScheduleEntity? schedule;
  final List<ScheduleEntity> schedules;
  final String? initialShiftId;

  @override
  State<ScheduleForm> createState() => _ScheduleFormState();
}

class _ScheduleFormState extends State<ScheduleForm> {
  ShiftEntity? _shift;
  late DateTime _workDate;
  late ScheduleStatus _status;
  final _selected = <String>{};
  late final TextEditingController _notesController;

  List<ScheduleEntity> get _editingSchedules => widget.editingSchedules.isNotEmpty
      ? widget.editingSchedules
      : widget.schedule == null
      ? const []
      : [widget.schedule!];

  ScheduleEntity? get _schedule =>
      _editingSchedules.isEmpty ? null : _editingSchedules.first;

  bool get _isEditing => _editingSchedules.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final schedule = _schedule;
    _workDate = schedule == null
        ? DateTime.parse(widget.selectedDate)
        : DateTime(
            schedule.workDate.year,
            schedule.workDate.month,
            schedule.workDate.day,
          );
    _status = schedule?.status ?? ScheduleStatus.draft;
    _notesController = TextEditingController(text: schedule?.notes ?? '');
    _selected.addAll(
      _editingSchedules.map((assignment) => assignment.employeeId),
    );
    for (final shift in widget.shifts) {
      if (shift.id == (schedule?.shiftId ?? widget.initialShiftId)) {
        _shift = shift;
        break;
      }
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            const SizedBox(height: 8),
            GawenDropdownMenu<ShiftEntity>(
              label: 'Nama shift *',
              hintText: 'Pilih shift',
              initialSelection: _shift,
              topPadding: 0,
              entries: widget.shifts
                  .map(
                    (shift) =>
                        DropdownMenuEntry(value: shift, label: shift.name),
                  )
                  .toList(),
              onSelected: (value) => setState(() {
                _shift = value;
                if (!_isEditing) _selected.clear();
              }),
            ),
            const SizedBox(height: 4),
            _DateField(date: _workDate, onSelect: _pickDate),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: _TimeValueField(
                    label: 'Jam mulai *',
                    value: _shift?.startTime,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimeValueField(
                    label: 'Jam selesai *',
                    value: _shift?.endTime,
                  ),
                ),
              ],
            ),
            if (_shift?.formattedDuration != null) ...[
              const SizedBox(height: 12),
              _DurationNotice(duration: _shift!.formattedDuration!),
            ],
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Divider(height: 1),
            ),
            const GawenLabel('Karyawan bertugas'),
            const SizedBox(height: 8),
            _EmployeePicker(
              selectedEmployees: _selectedEmployees,
              enabled:
                  _shift != null &&
                  (_isEditing ? _editSelectionLimit > 0 : _remaining > 0),
              onTap: _selectEmployees,
            ),
            if (_shift != null) ...[
              const SizedBox(height: 8),
              _CapacityNotice(summary: _summaryFor(_shift!.id)),
            ],
            const SizedBox(height: 12),
            GawenDropdownMenu<ScheduleStatus>(
              label: 'Status jadwal',
              topPadding: 0,
              initialSelection: _status,
              entries: ScheduleStatus.values
                  .map(
                    (status) => DropdownMenuEntry(
                      value: status,
                      label: _statusLabel(status),
                    ),
                  )
                  .toList(),
              onSelected: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(child: GawenLabel('Catatan')),
                Text('Opsional', style: GawenTextStyles.caption),
              ],
            ),
            const SizedBox(height: 7),
            TextField(
              controller: _notesController,
              maxLines: 3,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Tambahkan catatan untuk karyawan',
                alignLabelWithHint: true,
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 4),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _canSubmit ? _submit : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_rounded),
                const SizedBox(width: 8),
                Text(_isEditing ? 'Simpan perubahan' : 'Simpan jadwal'),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  bool get _canSubmit =>
      _shift != null &&
      (_isEditing
          ? _selected.isNotEmpty
          : _selected.isNotEmpty && _summaryFor(_shift!.id) != null);

  List<EmployeeEntity> get _selectedEmployees => widget.employees
      .where((employee) => _selected.contains(employee.id))
      .toList(growable: false);

  int get _remaining => _summaryFor(_shift?.id ?? '')?.remaining ?? 0;

  Future<void> _pickDate() async {
    final date = await showGawenDatePicker(context, initialDate: _workDate);
    if (date != null && mounted) {
      setState(() {
        _workDate = DateTime(date.year, date.month, date.day);
        if (!_isEditing) _selected.clear();
      });
    }
  }

  Future<void> _selectEmployees() async {
    final shift = _shift;
    if (shift == null ||
        (_isEditing ? _editSelectionLimit <= 0 : _remaining <= 0)) {
      return;
    }
    final confirmed = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.96,
        child: EmployeeSelectionSheet(
          employees: widget.employees,
          schedules: widget.schedules,
          selectedIds: _selected,
          shift: shift,
          workDate: _workDate,
          maxSelection: _isEditing ? _editSelectionLimit : _remaining,
          excludedAssignmentIds: _editingSchedules
              .map((assignment) => assignment.id)
              .toSet(),
        ),
      ),
    );
    if (confirmed != null && mounted) {
      setState(() {
        _selected
          ..clear()
          ..addAll(confirmed);
      });
    }
  }

  void _submit() {
    final notes = _notesController.text.trim();
    final bloc = context.read<ScheduleBloc>();
    final workDate = GawenDateFormatter.apiDate(_workDate);
    final schedule = _schedule;
    if (schedule != null) {
      bloc.add(
        ScheduleBulkUpdateRequested(
          assignmentIds: _editingSchedules
              .map((assignment) => assignment.id)
              .toList(growable: false),
          employeeIds: _selected.toList(growable: false),
          shiftId: _shift!.id,
          workDate: workDate,
          status: _status,
          notes: notes.isEmpty ? null : notes,
        ),
      );
      return;
    }
    if (_selected.length == 1) {
      bloc.add(
        ScheduleCreateRequested(
          employeeId: _selected.first,
          shiftId: _shift!.id,
          workDate: workDate,
          status: _status,
          notes: notes.isEmpty ? null : notes,
        ),
      );
    } else {
      bloc.add(
        ScheduleBulkCreateRequested(
          employeeIds: _selected.toList(),
          shiftId: _shift!.id,
          workDate: workDate,
          status: _status,
          notes: notes.isEmpty ? null : notes,
        ),
      );
    }
  }

  ScheduleCapacitySummary? _summaryFor(String shiftId) {
    final workDate = GawenDateFormatter.apiDate(_workDate);
    for (final summary in widget.capacitySummaries) {
      if (summary.shiftId == shiftId && summary.workDate == workDate) {
        return summary;
      }
    }
    final existingSummary = _schedule?.capacitySummary;
    if (existingSummary?.shiftId == shiftId &&
        existingSummary?.workDate == workDate) {
      return existingSummary;
    }
    return null;
  }

  int get _editSelectionLimit {
    final shift = _shift;
    if (shift == null) return 0;
    final summary = _summaryFor(shift.id);
    final workDate = GawenDateFormatter.apiDate(_workDate);
    final editingIds = _editingSchedules.map((assignment) => assignment.id).toSet();
    final groupSize = _editingSchedules
        .where(
          (assignment) =>
              assignment.shiftId == shift.id &&
              GawenDateFormatter.apiDate(assignment.workDate) == workDate,
        )
        .length;
    final filledOutsideGroup = widget.schedules
        .where(
          (assignment) =>
              assignment.shiftId == shift.id &&
              GawenDateFormatter.apiDate(assignment.workDate) == workDate &&
              !editingIds.contains(assignment.id),
        )
        .length;
    final availableSlots = summary != null
        ? summary.remaining + groupSize
        : shift.capacity - filledOutsideGroup;
    return availableSlots > _selected.length
        ? availableSlots
        : _selected.length;
  }
}

String _statusLabel(ScheduleStatus status) => switch (status) {
  ScheduleStatus.draft => 'Draf',
  ScheduleStatus.published => 'Terjadwal',
  ScheduleStatus.cancelled => 'Dibatalkan',
};

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onSelect});

  final DateTime date;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 7),
          child: GawenLabel('Tanggal *'),
        ),
        OutlinedButton(
          onPressed: onSelect,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            foregroundColor: GawenColors.text,
            side: const BorderSide(color: GawenColors.border),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(GawenRadius.md),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${date.day.toString().padLeft(2, '0')}/'
                  '${date.month.toString().padLeft(2, '0')}/'
                  '${date.year}',
                ),
              ),
              const Icon(Icons.calendar_today_outlined, size: 18),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TimeValueField extends StatelessWidget {
  const _TimeValueField({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 7),
          child: GawenLabel(label),
        ),
        InputDecorator(
          decoration: const InputDecoration(
            suffixIcon: Icon(Icons.schedule_outlined, size: 18),
          ),
          child: Text(
            GawenTimeFormatter.format24Hour(value),
            style: GawenTextStyles.body,
          ),
        ),
      ],
    ),
  );
}

class _DurationNotice extends StatelessWidget {
  const _DurationNotice({required this.duration});

  final String duration;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: GawenColors.primarySoft,
      borderRadius: BorderRadius.circular(GawenRadius.md),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.schedule_outlined,
          size: 16,
          color: GawenColors.primary,
        ),
        const SizedBox(width: 8),
        Text(
          'Durasi $duration',
          style: const TextStyle(
            color: GawenColors.primaryDark,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _CapacityNotice extends StatelessWidget {
  const _CapacityNotice({required this.summary});

  final ScheduleCapacitySummary? summary;

  @override
  Widget build(BuildContext context) {
    final value = summary;
    final message = value == null
        ? 'Memuat informasi kapasitas shift...'
        : value.isFull
        ? 'Kapasitas penuh · ${value.filled} dari ${value.capacity} karyawan'
        : '${value.remaining} slot tersedia · '
              '${value.filled} dari ${value.capacity} karyawan';
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(message, style: GawenTextStyles.caption),
    );
  }
}

class _EmployeePicker extends StatelessWidget {
  const _EmployeePicker({
    required this.selectedEmployees,
    required this.enabled,
    required this.onTap,
  });

  final List<EmployeeEntity> selectedEmployees;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(GawenRadius.md),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(GawenRadius.md),
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GawenRadius.md),
              border: Border.all(color: GawenColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.people_outline_rounded,
                  color: GawenColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedEmployees.isEmpty
                        ? 'Pilih karyawan'
                        : '${selectedEmployees.length} karyawan dipilih',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selectedEmployees.isEmpty
                          ? GawenColors.muted
                          : GawenColors.text,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: GawenColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
      if (selectedEmployees.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: selectedEmployees
              .map((employee) => _EmployeeChip(name: employee.name))
              .toList(growable: false),
        ),
      ],
    ],
  );
}

class _EmployeeChip extends StatelessWidget {
  const _EmployeeChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: GawenColors.primarySoft,
      borderRadius: BorderRadius.circular(GawenRadius.sm),
    ),
    child: Text(
      name,
      style: const TextStyle(
        color: GawenColors.primaryDark,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
