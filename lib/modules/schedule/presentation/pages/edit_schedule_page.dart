import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/gawen_widgets.dart';
import '../../../employee/domain/entities/employee_entity.dart';
import '../../../employee/presentation/bloc/employee_bloc.dart';
import '../../../shift/presentation/bloc/shift_bloc.dart';
import '../../domain/entities/schedule_entity.dart';
import '../bloc/schedule_bloc.dart';

class EditSchedulePage extends StatefulWidget {
  const EditSchedulePage({required this.schedule, super.key});

  final ScheduleEntity schedule;

  @override
  State<EditSchedulePage> createState() => _EditSchedulePageState();
}

class _EditSchedulePageState extends State<EditSchedulePage> {
  late String _employeeId = widget.schedule.employeeId;
  late String? _shiftId = widget.schedule.shiftId;
  late String _workDate = widget.schedule.workDate.toIso8601String().substring(
    0,
    10,
  );

  @override
  Widget build(BuildContext context) {
    final shifts = context
        .watch<ShiftBloc>()
        .state
        .shifts
        .where((shift) => shift.isActive)
        .toList(growable: false);
    final employees = context
        .watch<EmployeeBloc>()
        .state
        .managedEmployees
        .where((employee) => employee.status == EmployeeEmploymentStatus.active)
        .toList(growable: false);

    return BlocListener<ScheduleBloc, ScheduleState>(
      listenWhen: (previous, current) =>
          previous.operationStatus != current.operationStatus,
      listener: (context, state) {
        if (state.operationStatus == ScheduleOperationStatus.success) {
          Navigator.pop(context);
        } else if (state.operationStatus == ScheduleOperationStatus.failure) {
          GawenToast.error(
            context,
            message: state.operationMessage ?? 'Jadwal gagal diperbarui.',
          );
        }
      },
      child: GawenPage(
        appBar: AppBar(title: const Text('Edit jadwal')),
        child: ListView(
          children: [
            Text(
              'Tanggal kerja',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(_workDate),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: _shiftId,
              decoration: const InputDecoration(labelText: 'Shift aktif'),
              items: shifts
                  .map(
                    (shift) => DropdownMenuItem(
                      value: shift.id,
                      child: Text(
                        '${shift.name} (${shift.startTime}–${shift.endTime})',
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _shiftId = value),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: _employeeId,
              decoration: const InputDecoration(labelText: 'Karyawan'),
              items: employees
                  .map(
                    (employee) => DropdownMenuItem(
                      value: employee.id,
                      child: Text(employee.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _employeeId = value);
              },
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _shiftId == null ? null : _submit,
              child: const Text('Simpan perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDate: DateTime.parse(_workDate),
    );
    if (date == null || !mounted) return;
    setState(() {
      _workDate =
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    });
  }

  void _submit() => context.read<ScheduleBloc>().add(
    ScheduleUpdateRequested(
      assignmentId: widget.schedule.id,
      employeeId: _employeeId == widget.schedule.employeeId
          ? null
          : _employeeId,
      shiftId: _shiftId == widget.schedule.shiftId ? null : _shiftId,
      workDate:
          _workDate ==
              widget.schedule.workDate.toIso8601String().substring(0, 10)
          ? null
          : _workDate,
    ),
  );
}
