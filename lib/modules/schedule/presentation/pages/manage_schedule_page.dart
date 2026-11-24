import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/theme/app_theme.dart';

import '../../../../core/widgets/gawen_widgets.dart';
import '../../../employee/domain/entities/employee_entity.dart';
import '../../../employee/presentation/bloc/employee_bloc.dart';
import '../../../shift/presentation/bloc/shift_bloc.dart';
import '../../domain/entities/schedule_entity.dart';
import '../bloc/schedule_bloc.dart';
import '../widgets/schedule_form.dart';

class ManageSchedulePage extends StatelessWidget {
  const ManageSchedulePage({
    super.key,
    required this.selectedDate,
    this.initialShiftId,
    this.editingSchedules = const [],
  });

  final String selectedDate;
  final String? initialShiftId;
  final List<ScheduleEntity> editingSchedules;

  @override
  Widget build(BuildContext context) {
    final availableShifts = context
        .watch<ShiftBloc>()
        .state
        .shifts
        .where((shift) => shift.isActive)
        .toList();
    final schedule = editingSchedules.firstOrNull;
    final currentShift = schedule?.shift;
    if (currentShift != null &&
        !availableShifts.any((shift) => shift.id == currentShift.id)) {
      availableShifts.add(currentShift);
    }

    final employeeState = context.watch<EmployeeBloc>().state;
    final employees = employeeState.managedEmployees
        .where((employee) => employee.status == EmployeeEmploymentStatus.active)
        .toList();
    for (final assignment in editingSchedules) {
      if (employees.any((employee) => employee.id == assignment.employeeId)) {
        continue;
      }
      EmployeeEntity? managedEmployee;
      for (final employee in employeeState.managedEmployees) {
        if (employee.id == assignment.employeeId) {
          managedEmployee = employee;
          break;
        }
      }
      employees.add(
        managedEmployee ??
            EmployeeEntity(
              id: assignment.employee.id,
              name: assignment.employee.name,
              photoProfile: assignment.employee.photoProfile,
              position: assignment.employee.position,
              status: EmployeeEmploymentStatus.inactive,
            ),
      );
    }
    final scheduleState = context.watch<ScheduleBloc>().state;
    final capacitySummaries = scheduleState.capacitySummaries;
    final isEditing = editingSchedules.isNotEmpty;

    return BlocListener<ScheduleBloc, ScheduleState>(
      listenWhen: (previous, current) =>
          previous.operationStatus != current.operationStatus,
      listener: (context, state) {
        if (state.operationStatus == ScheduleOperationStatus.success) {
          Navigator.pop(context);
        } else if (state.operationStatus == ScheduleOperationStatus.failure) {
          GawenToast.error(
            context,
            message:
                state.operationMessage ??
                (isEditing
                    ? 'Jadwal gagal diperbarui.'
                    : 'Jadwal gagal dibuat.'),
          );
        }
      },
      child: GawenPage(
        appBar: GawenAppBar(
          title: isEditing ? 'Edit jadwal' : 'Buat jadwal',
          isLeadingEnabled: true,
          leadingWidth: 60,
          height: 60,
        ),
        padding: const EdgeInsets.symmetric(
          vertical: 0,
          horizontal: GawenSpacing.pageHorizontal,
        ),
        scrollable: false,
        child: availableShifts.isEmpty || employees.isEmpty
            ? _EmptyCreateState(
                hasShifts: availableShifts.isNotEmpty,
                hasEmployees: employees.isNotEmpty,
              )
            : ScheduleForm(
                shifts: availableShifts,
                employees: employees,
                selectedDate: selectedDate,
                initialShiftId: initialShiftId,
                editingSchedules: editingSchedules,
                capacitySummaries: capacitySummaries,
                schedules: scheduleState.schedules,
              ),
      ),
    );
  }
}

class _EmptyCreateState extends StatelessWidget {
  const _EmptyCreateState({
    required this.hasShifts,
    required this.hasEmployees,
  });

  final bool hasShifts;
  final bool hasEmployees;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      !hasShifts
          ? 'Buat shift aktif terlebih dahulu.'
          : 'Belum ada karyawan aktif.',
      textAlign: TextAlign.center,
    ),
  );
}
