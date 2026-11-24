import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/widgets/gawen_card.dart';
import 'package:frontend/core/widgets/gawen_employee_avatar.dart';
import 'package:frontend/modules/employee/domain/entities/employee_entity.dart';
import 'package:frontend/modules/employee/presentation/widgets/employee_status_badge.dart';
import 'package:go_router/go_router.dart';

class EmployeeListTile extends StatelessWidget {
  const EmployeeListTile({required this.employee, super.key});

  final EmployeeEntity employee;

  @override
  Widget build(BuildContext context) {
    return GawenCard(
      margin: const EdgeInsets.only(bottom: GawenSpacing.sm),
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.employeeDetailPath(employee.id)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        leading: GawenEmployeeAvatar(
          employeeId: employee.id,
          name: employee.name,
          imageUrl: employee.photoProfile,
          size: 44,
        ),
        title: Text(
          employee.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: employee.position?.isNotEmpty == true
            ? Text(
                employee.position!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            EmployeeStatusBadge(status: employee.status),
            const SizedBox(width: 8),
            const Icon(CupertinoIcons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class EmployeeAccessDenied extends StatelessWidget {
  const EmployeeAccessDenied({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text(
        'Daftar karyawan hanya dapat diakses oleh pemilik usaha.',
        textAlign: TextAlign.center,
      ),
    ),
  );
}

class RequestJoinButton extends StatelessWidget {
  const RequestJoinButton({
    super.key,
    required this.onPressed,
    required this.personLength,
    this.loading = false,
    this.failed = false,
  });

  final VoidCallback onPressed;
  final int personLength;
  final bool loading;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF2F8F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFD4E8DC)),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  CupertinoIcons.person_3,
                  color: GawenColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Permintaan bergabung',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      loading
                          ? 'Memuat permintaan...'
                          : failed
                          ? 'Tidak dapat memuat. Ketuk untuk mencoba lagi.'
                          : personLength == 0
                          ? 'Belum ada permintaan bergabung'
                          : '$personLength permintaan menunggu ditinjau',
                      style: const TextStyle(
                        fontSize: 11,
                        color: GawenColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (personLength > 0)
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 24,
                    minHeight: 24,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE24B50),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$personLength',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              const Icon(
                CupertinoIcons.chevron_right,
                color: GawenColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
