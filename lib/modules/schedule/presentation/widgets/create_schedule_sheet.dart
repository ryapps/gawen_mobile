import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../employee/domain/entities/employee_entity.dart';
import '../../../shift/domain/entities/shift_entity.dart';
import '../bloc/schedule_bloc.dart';
import '../../domain/entities/schedule_entity.dart';

class CreateScheduleSheet extends StatefulWidget {
  const CreateScheduleSheet({
    required this.shifts,
    required this.employees,
    required this.selectedDate,
    required this.capacitySummaries,
    this.initialShiftId,
    super.key,
  });

  final List<ShiftEntity> shifts;
  final List<EmployeeEntity> employees;
  final String selectedDate;
  final List<ScheduleCapacitySummary> capacitySummaries;
  final String? initialShiftId;

  @override
  State<CreateScheduleSheet> createState() => _CreateScheduleSheetState();
}

class _CreateScheduleSheetState extends State<CreateScheduleSheet> {
  ShiftEntity? _shift;
  final _selected = <String>{};

  @override
  void initState() {
    super.initState();
    for (final shift in widget.shifts) {
      if (shift.id == widget.initialShiftId) {
        _shift = shift;
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 20,
    ),
    child: ListView(
      shrinkWrap: true,
      children: [
        const Text(
          'Buat jadwal',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text('Tanggal kerja: ${widget.selectedDate}'),
        const SizedBox(height: 16),
        DropdownButtonFormField<ShiftEntity>(
          initialValue: _shift,
          decoration: const InputDecoration(labelText: 'Shift aktif'),
          items: widget.shifts
              .map(
                (shift) => DropdownMenuItem(
                  value: shift,
                  child: Text(
                    '${shift.name} (${shift.startTime}–${shift.endTime})',
                  ),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() {
            _shift = value;
            if (_selected.length > (value?.capacity ?? 1)) {
              _selected.clear();
            }
          }),
        ),
        if (_shift != null) ...[
          const SizedBox(height: 10),
          _CapacityInfo(shift: _shift!, summary: _summaryFor(_shift!.id)),
        ],
        const SizedBox(height: 14),
        const Text(
          'Pilih karyawan',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        if (_shift != null) ...[
          const SizedBox(height: 4),
          Text(
            '${_selected.length} dipilih dari $_remaining slot tersedia',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
        ...widget.employees.map(
          (employee) => CheckboxListTile(
            value: _selected.contains(employee.id),
            title: Text(employee.name),
            subtitle: employee.position == null
                ? null
                : Text(employee.position!),
            onChanged: _canSelectMore(employee.id)
                ? (checked) => setState(() {
                    if (checked == true) {
                      _selected.add(employee.id);
                    } else {
                      _selected.remove(employee.id);
                    }
                  })
                : null,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed:
              _shift == null ||
                  _selected.isEmpty ||
                  _summaryFor(_shift!.id) == null
              ? null
              : _submit,
          child: const Text('Simpan jadwal'),
        ),
      ],
    ),
  );

  void _submit() {
    final bloc = context.read<ScheduleBloc>();
    if (_selected.length == 1) {
      bloc.add(
        ScheduleCreateRequested(
          employeeId: _selected.first,
          shiftId: _shift!.id,
          workDate: widget.selectedDate,
        ),
      );
    } else {
      bloc.add(
        ScheduleBulkCreateRequested(
          employeeIds: _selected.toList(),
          shiftId: _shift!.id,
          workDate: widget.selectedDate,
        ),
      );
    }
  }

  ScheduleCapacitySummary? _summaryFor(String shiftId) {
    for (final summary in widget.capacitySummaries) {
      if (summary.shiftId == shiftId &&
          summary.workDate == widget.selectedDate) {
        return summary;
      }
    }
    return null;
  }

  int get _remaining => _summaryFor(_shift?.id ?? '')?.remaining ?? 0;

  bool _canSelectMore(String employeeId) =>
      _summaryFor(_shift?.id ?? '') != null &&
      (_selected.contains(employeeId) || _selected.length < _remaining);
}

class _CapacityInfo extends StatelessWidget {
  const _CapacityInfo({required this.shift, required this.summary});

  final ShiftEntity shift;
  final ScheduleCapacitySummary? summary;

  @override
  Widget build(BuildContext context) {
    if (summary == null) return const Text('Memuat kapasitas shift...');
    return Text(
      '${shift.name} • ${shift.startTime}–${shift.endTime}\n'
      '${summary!.filled} dari ${summary!.capacity} slot terisi • '
      '${summary!.isFull ? 'Kapasitas penuh' : '${summary!.remaining} slot tersisa'}',
      style: TextStyle(
        color: summary!.isFull ? Colors.orange.shade800 : Colors.grey.shade700,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
