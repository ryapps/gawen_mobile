import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/theme/app_theme.dart';

import '../../../../core/widgets/gawen_widgets.dart';
import '../../../employee/domain/entities/employee_entity.dart';
import '../../../employee/presentation/bloc/employee_bloc.dart';
import '../../../shift/presentation/bloc/shift_bloc.dart';
import '../bloc/schedule_bloc.dart';
import '../widgets/create_schedule_sheet.dart';

class CreateSchedulePage extends StatelessWidget {
  const CreateSchedulePage({
    super.key,
    required this.selectedDate,
    this.initialShiftId,
  });

  final String selectedDate;
  final String? initialShiftId;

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
    final scheduleState = context.watch<ScheduleBloc>().state;
    final capacitySummaries = scheduleState.capacitySummaries;

    return BlocListener<ScheduleBloc, ScheduleState>(
      listenWhen: (previous, current) =>
          previous.operationStatus != current.operationStatus,
      listener: (context, state) {
        if (state.operationStatus == ScheduleOperationStatus.success) {
          Navigator.pop(context);
        } else if (state.operationStatus == ScheduleOperationStatus.failure) {
          GawenToast.error(
            context,
            message: state.operationMessage ?? 'Jadwal gagal dibuat.',
          );
        }
      },
      child: GawenPage(
        appBar: GawenAppBar(
          title: 'Buat jadwal',
          isLeadingEnabled: true,
          leadingWidth: 60,
          height: 60,
        ),
        padding: const EdgeInsets.symmetric(
          vertical: 0,
          horizontal: GawenSpacing.pageHorizontal,
        ),
        scrollable: false,
        child: shifts.isEmpty || employees.isEmpty
            ? _EmptyCreateState(
                hasShifts: shifts.isNotEmpty,
                hasEmployees: employees.isNotEmpty,
              )
            : CreateScheduleSheet(
                shifts: shifts,
                employees: employees,
                selectedDate: selectedDate,
                initialShiftId: initialShiftId,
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
