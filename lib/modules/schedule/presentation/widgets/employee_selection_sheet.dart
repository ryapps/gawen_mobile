import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:frontend/core/widgets/app_bar.dart';
import 'package:frontend/core/widgets/gawen_button.dart';
import 'package:frontend/core/widgets/gawen_text_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/gawen_time_formatter.dart';
import '../../../../core/widgets/gawen_employee_avatar.dart';
import '../../../../core/widgets/gawen_card.dart';
import '../../../employee/domain/entities/employee_entity.dart';
import '../../../shift/domain/entities/shift_entity.dart';
import '../../domain/entities/schedule_entity.dart';

class EmployeeSelectionSheet extends StatefulWidget {
  const EmployeeSelectionSheet({
    required this.employees,
    required this.schedules,
    required this.selectedIds,
    required this.shift,
    required this.workDate,
    required this.maxSelection,
    this.excludedAssignmentId,
    this.excludedAssignmentIds = const {},
    this.singleSelection = false,
    super.key,
  });

  final List<EmployeeEntity> employees;
  final List<ScheduleEntity> schedules;
  final Set<String> selectedIds;
  final ShiftEntity shift;
  final DateTime workDate;
  final int maxSelection;
  final String? excludedAssignmentId;
  final Set<String> excludedAssignmentIds;
  final bool singleSelection;

  @override
  State<EmployeeSelectionSheet> createState() => _EmployeeSelectionSheetState();
}

class _EmployeeSelectionSheetState extends State<EmployeeSelectionSheet> {
  late final _selection = Set<String>.of(widget.selectedIds);
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EmployeeEntity> get _filteredEmployees {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.employees;
    return widget.employees
        .where(
          (employee) =>
              employee.name.toLowerCase().contains(query) ||
              (employee.position?.toLowerCase().contains(query) ?? false),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) => Material(
    color: GawenColors.background,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
    clipBehavior: Clip.antiAlias,
    child: SafeArea(
      top: false,
      child: Column(
        children: [
          SizedBox(height: 16),
          GawenAppBar(
            title: 'Pilih karyawan',
            isLeadingEnabled: true,
            leadingWidth: 60,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: GawenSpacing.pageHorizontal,
                vertical: GawenSpacing.pageVertical,
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                _ShiftSummary(shift: widget.shift, workDate: widget.workDate),
                const SizedBox(height: 16),
                GawenTextField(
                  controller: _searchController,
                  hint: 'Cari karyawan',
                  icon: CupertinoIcons.search,
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Text(
                      'Anggota tim',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${widget.employees.length}',
                      style: GawenTextStyles.caption,
                    ),
                    const Spacer(),
                    Text(
                      '${_selection.length} dipilih',
                      style: GawenTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_filteredEmployees.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 36),
                    child: Center(child: Text('Karyawan tidak ditemukan.')),
                  )
                else
                  ..._filteredEmployees.map(_buildEmployeeCard),
              ],
            ),
          ),
          _buildFooter(context),
        ],
      ),
    ),
  );

  Widget _buildEmployeeCard(EmployeeEntity employee) {
    final conflict = _conflictFor(employee);
    final isSelected = _selection.contains(employee.id);
    final canSelect =
        (conflict == null || isSelected) &&
        (isSelected ||
            widget.singleSelection ||
            _selection.length < widget.maxSelection);
    final borderColor = conflict != null
        ? const Color(0xFFF2D8D4)
        : isSelected
        ? GawenColors.primary
        : GawenColors.border;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: conflict != null
            ? const Color(0xFFFFFBFA)
            : isSelected
            ? const Color(0xFFF4FBF6)
            : Colors.white,
        borderRadius: BorderRadius.circular(GawenRadius.md),
        child: InkWell(
          onTap: canSelect ? () => _toggleEmployee(employee.id) : null,
          borderRadius: BorderRadius.circular(GawenRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GawenRadius.md),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                GawenEmployeeAvatar(
                  employeeId: employee.id,
                  name: employee.name,
                  imageUrl: employee.photoProfile,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (employee.position?.trim().isNotEmpty ?? false) ...[
                        const SizedBox(height: 3),
                        Text(
                          employee.position!,
                          style: GawenTextStyles.caption,
                        ),
                      ],
                      const SizedBox(height: 6),
                      if (conflict == null)
                        const _EmployeeAvailability(
                          label: 'Tersedia',
                          color: GawenColors.primary,
                          icon: Icons.check_circle_outline_rounded,
                        )
                      else
                        _ConflictNotice(schedule: conflict),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _SelectionCheckbox(
                  selected: isSelected,
                  enabled: canSelect,
                  onTap: canSelect ? () => _toggleEmployee(employee.id) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: GawenColors.border)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              '${_selection.length} karyawan dipilih',
              style: GawenTextStyles.body,
            ),
          ],
        ),
        const SizedBox(height: 16),
        GawenPrimaryButton(
          icon: CupertinoIcons.checkmark,
          label: 'Simpan',
          onPressed: _selection.isEmpty
              ? null
              : () => Navigator.of(context).pop(_selection),
        ),
      ],
    ),
  );

  void _toggleEmployee(String employeeId) {
    setState(() {
      if (widget.singleSelection) {
        if (!_selection.remove(employeeId)) {
          _selection
            ..clear()
            ..add(employeeId);
        }
        return;
      }
      if (!_selection.add(employeeId)) _selection.remove(employeeId);
    });
  }

  ScheduleEntity? _conflictFor(EmployeeEntity employee) {
    final candidate = _scheduleInterval(
      widget.workDate,
      widget.shift.startTime,
      widget.shift.endTime,
    );
    for (final schedule in widget.schedules) {
      if (schedule.id == widget.excludedAssignmentId ||
          widget.excludedAssignmentIds.contains(schedule.id) ||
          schedule.employeeId != employee.id ||
          schedule.status == ScheduleStatus.cancelled) {
        continue;
      }
      final existing = _scheduleInterval(
        schedule.workDate,
        schedule.startTime,
        schedule.endTime,
      );
      if (candidate.$1 < existing.$2 && existing.$1 < candidate.$2) {
        return schedule;
      }
    }
    return null;
  }
}

class _ShiftSummary extends StatelessWidget {
  const _ShiftSummary({required this.shift, required this.workDate});

  final ShiftEntity shift;
  final DateTime workDate;

  @override
  Widget build(BuildContext context) => GawenCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: GawenColors.warningSoft,
            borderRadius: BorderRadius.circular(GawenRadius.sm),
          ),
          child: const Icon(
            Icons.wb_sunny_outlined,
            color: GawenColors.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shift.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                '${GawenDateFormatter.longDate(workDate)} · '
                '${GawenTimeFormatter.format24Hour(shift.startTime)} – '
                '${GawenTimeFormatter.format24Hour(shift.endTime)}',
                style: GawenTextStyles.caption,
              ),
            ],
          ),
        ),
        if (shift.formattedDuration != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: GawenColors.background,
              borderRadius: BorderRadius.circular(GawenRadius.sm),
            ),
            child: Text(
              shift.formattedDuration!,
              style: const TextStyle(fontSize: 10, color: GawenColors.muted),
            ),
          ),
      ],
    ),
  );
}

class _EmployeeAvailability extends StatelessWidget {
  const _EmployeeAvailability({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 4),
      Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

class _ConflictNotice extends StatelessWidget {
  const _ConflictNotice({required this.schedule});

  final ScheduleEntity schedule;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _EmployeeAvailability(
        label: 'Jadwal bentrok',
        color: GawenColors.error,
        icon: Icons.warning_amber_rounded,
      ),
      const SizedBox(height: 2),
      Text(
        '${schedule.shift?.name ?? 'Shift'} · '
        '${GawenDateFormatter.longDate(schedule.workDate)}\n'
        '${GawenTimeFormatter.format24Hour(schedule.startTime)} – '
        '${GawenTimeFormatter.format24Hour(schedule.endTime)}. Tidak dapat dipilih.',
        style: const TextStyle(
          color: GawenColors.error,
          fontSize: 9,
          height: 1.35,
        ),
      ),
    ],
  );
}

class _SelectionCheckbox extends StatelessWidget {
  const _SelectionCheckbox({
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(4),
    child: SizedBox(
      width: 24,
      height: 30,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            color: selected ? GawenColors.primary : Colors.transparent,
            border: Border.all(
              color: !enabled && !selected
                  ? GawenColors.border
                  : selected
                  ? GawenColors.primary
                  : GawenColors.muted,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          child: selected
              ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
              : null,
        ),
      ),
    ),
  );
}

(int, int) _scheduleInterval(DateTime date, String startTime, String endTime) {
  final startMinutes = _minutesFromTime(startTime);
  final endMinutes = _minutesFromTime(endTime);
  final day = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(1970)).inDays;
  final start = day * 1440 + startMinutes;
  var end = day * 1440 + endMinutes;
  if (end <= start) end += 1440;
  return (start, end);
}

int _minutesFromTime(String value) {
  final parts = value.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}
