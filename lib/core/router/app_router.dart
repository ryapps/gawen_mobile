import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/modules/invitation/presentation/pages/accept_invitation_page.dart';
import 'package:frontend/modules/invitation/presentation/pages/join_organization_page.dart';
import 'package:frontend/modules/invitation/presentation/pages/join_request_page.dart';
import 'package:frontend/modules/invitation/domain/entities/join_request_entity.dart';
import 'package:frontend/modules/invitation/presentation/pages/owner_join_requests_page.dart';
import 'package:frontend/modules/invitation/presentation/pages/owner_join_request_detail_page.dart';
import 'package:go_router/go_router.dart';

import '../../modules/invitation/presentation/pages/pending_approval_page.dart';
import '../../modules/auth/presentation/bloc/auth_bloc.dart';
import '../../modules/home/presentation/pages/home_page.dart';
import '../../modules/auth/presentation/pages/edit_profile_page.dart';
import '../../modules/auth/presentation/pages/login_page.dart';
import '../../modules/auth/presentation/pages/login_mode.dart';
import '../../modules/auth/presentation/pages/onboarding/onboarding_page.dart';
import '../../modules/auth/presentation/pages/registration_page.dart';
import '../../modules/auth/presentation/pages/onboarding/splash_page.dart';
import '../../modules/auth/presentation/pages/welcome_page.dart';
import '../../modules/employee/presentation/pages/employees_page.dart';
import '../../modules/invitation/presentation/pages/invite_employee_page.dart';
import '../../modules/employee/presentation/pages/employee_detail_page.dart';
import '../../modules/employee/presentation/pages/edit_employee_page.dart';
import '../../modules/more/presentation/pages/more_page.dart';
import '../../modules/home/presentation/pages/permission_page.dart';
import '../../modules/schedule/presentation/pages/schedule_page.dart';
import '../../modules/schedule/presentation/pages/manage_schedule_page.dart';
import '../../modules/schedule/presentation/pages/schedule_detail_page.dart';
import '../../modules/schedule/presentation/pages/employee_my_schedule_page.dart';
import '../../modules/schedule/presentation/pages/employee_schedule_detail_page.dart';
import '../../modules/schedule/presentation/pages/attendance_placeholder_page.dart';
import '../../modules/schedule/domain/entities/schedule_entity.dart';
import '../../modules/shift/presentation/pages/shift_form_page.dart';
import '../../modules/shift/presentation/pages/shifts_page.dart';
import '../../modules/shift/domain/entities/shift_entity.dart';
import '../../modules/organization/presentation/pages/edit_organization_page.dart';
import 'route_names.dart';

class AuthRouterRefresh extends ChangeNotifier {
  AuthRouterRefresh(AuthBloc authBloc) {
    _subscription = authBloc.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

String _landingPath(AuthState auth) => switch (auth.membershipAccess) {
  MembershipAccess.active =>
    auth.requiresOrganizationSetup
        ? AppRoutes.organizationSetup
        : AppRoutes.home,
  MembershipAccess.pending => AppRoutes.pending,
  MembershipAccess.none => AppRoutes.join,
};

String? resolveAuthRedirect({
  required String location,
  required AuthState auth,
  String? returnTo,
  bool preserveInvitationLogin = false,
}) {
  const publicPaths = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.welcome,
    AppRoutes.login,
    AppRoutes.ownerRegistration,
    AppRoutes.employeeRegistration,
    AppRoutes.invitation,
  };
  const ownerOnlyPaths = {
    AppRoutes.employees,
    AppRoutes.inviteEmployee,
    AppRoutes.ownerJoinRequests,
    AppRoutes.editOrganization,
    AppRoutes.scheduleCreate,
    AppRoutes.scheduleDetail,
    AppRoutes.scheduleEdit,
    AppRoutes.shifts,
    AppRoutes.shiftCreate,
    AppRoutes.shiftEdit,
  };
  const employeeOnlyPaths = {AppRoutes.attendance};
  final hasVerifiedSession = auth.hasVerifiedSession;
  final isRestoring =
      auth.status == AuthStatus.initial || auth.status == AuthStatus.restoring;

  if (location == AppRoutes.splash) {
    if (hasVerifiedSession) return _landingPath(auth);
    return null;
  }

  if (isRestoring) return AppRoutes.splash;

  if (!hasVerifiedSession) {
    if (publicPaths.contains(location)) return null;
    return Uri(
      path: AppRoutes.login,
      queryParameters: {'from': location},
    ).toString();
  }

  if (location == AppRoutes.login && preserveInvitationLogin) return null;

  if (location == AppRoutes.pending) {
    return switch (auth.membershipAccess) {
      MembershipAccess.pending => null,
      MembershipAccess.active => _landingPath(auth),
      MembershipAccess.none => AppRoutes.join,
    };
  }

  if (location == AppRoutes.organizationSetup) {
    if (auth.membershipAccess != MembershipAccess.active || !auth.isOwner) {
      return _landingPath(auth);
    }
    return auth.requiresOrganizationSetup ? null : AppRoutes.home;
  }

  if (auth.requiresOrganizationSetup) return AppRoutes.organizationSetup;

  if (location == AppRoutes.requests &&
      auth.membershipAccess == MembershipAccess.pending) {
    return AppRoutes.pending;
  }

  if (location == AppRoutes.home) {
    return switch (auth.membershipAccess) {
      MembershipAccess.active =>
        auth.requiresOrganizationSetup ? AppRoutes.organizationSetup : null,
      MembershipAccess.pending => AppRoutes.pending,
      MembershipAccess.none => AppRoutes.join,
    };
  }

  final isEmployeeManagementPath = _isEmployeeManagementPath(location);
  final isOwnerJoinRequestPath = _isOwnerJoinRequestPath(location);
  final isShiftPath = _isShiftPath(location);
  if ((ownerOnlyPaths.contains(location) ||
          isEmployeeManagementPath ||
          isOwnerJoinRequestPath ||
          isShiftPath) &&
      !auth.isOwner) {
    return AppRoutes.permission;
  }

  final isEmployeeScheduleDetailPath = _isEmployeeScheduleDetailPath(location);
  if ((employeeOnlyPaths.contains(location) || isEmployeeScheduleDetailPath) &&
      auth.isOwner) {
    return AppRoutes.schedule;
  }

  if (location == AppRoutes.team && auth.isOwner) {
    return AppRoutes.permission;
  }

  const activeAccessPaths = {
    AppRoutes.organization,
    AppRoutes.editOrganization,
    AppRoutes.employees,
    AppRoutes.inviteEmployee,
    AppRoutes.ownerJoinRequests,
    AppRoutes.schedule,
    AppRoutes.attendance,
    AppRoutes.scheduleCreate,
    AppRoutes.scheduleEdit,
    AppRoutes.shifts,
    AppRoutes.shiftCreate,
    AppRoutes.shiftEdit,
    AppRoutes.more,
    AppRoutes.editProfile,
    AppRoutes.team,
    AppRoutes.permission,
  };
  if ((activeAccessPaths.contains(location) ||
          isEmployeeScheduleDetailPath ||
          isEmployeeManagementPath ||
          isOwnerJoinRequestPath ||
          isShiftPath) &&
      auth.membershipAccess != MembershipAccess.active) {
    return _landingPath(auth);
  }

  if (location == AppRoutes.join || location == AppRoutes.requests) {
    return null;
  }

  if (publicPaths.contains(location) && location != AppRoutes.invitation) {
    if (location == AppRoutes.login && returnTo != null) {
      if (returnTo == AppRoutes.join || returnTo == AppRoutes.requests) {
        return returnTo;
      }
      if (returnTo == AppRoutes.home || returnTo == AppRoutes.pending) {
        return _landingPath(auth);
      }
    }
    return _landingPath(auth);
  }

  return null;
}

bool _isEmployeeScheduleDetailPath(String location) {
  final segments = Uri.parse(location).pathSegments;
  return segments.length == 2 &&
      segments.first == 'my-schedule' &&
      segments.last.isNotEmpty;
}

bool _isEmployeeManagementPath(String location) {
  final segments = Uri.parse(location).pathSegments;
  return segments.length >= 2 &&
      segments.first == 'employees' &&
      segments[1] != 'invite';
}

bool _isOwnerJoinRequestPath(String location) {
  final segments = Uri.parse(location).pathSegments;
  return segments.length == 2 &&
      segments.first == 'join-requests' &&
      segments.last.isNotEmpty;
}

bool _isShiftPath(String location) {
  final segments = Uri.parse(location).pathSegments;
  return segments.length >= 2 &&
      segments[0] == 'schedule' &&
      segments[1] == 'shifts';
}

GoRouter createAppRouter(
  AuthBloc authBloc,
  AuthRouterRefresh refresh,
) => GoRouter(
  initialLocation: AppRoutes.splash,
  refreshListenable: refresh,
  redirect: (context, state) => resolveAuthRedirect(
    location: state.uri.path,
    auth: authBloc.state,
    returnTo: state.uri.queryParameters['from'],
    preserveInvitationLogin: state.extra is InvitationLoginIntent,
  ),
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      name: 'onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: AppRoutes.welcome,
      name: 'welcome',
      builder: (context, state) => const WelcomePage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      builder: (context, state) {
        final extra = state.extra;
        return LoginPage(
          returnTo: state.uri.queryParameters['from'],
          invitationToken: extra is InvitationLoginIntent
              ? extra.token
              : extra is String
              ? extra
              : null,
          initialMode: extra == LoginMode.owner
              ? LoginMode.owner
              : LoginMode.employee,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.ownerRegistration,
      name: 'owner-registration',
      builder: (context, state) => RegistrationPage(
        isOwner: true,
        invitationToken: state.extra is InvitationLoginIntent
            ? (state.extra! as InvitationLoginIntent).token
            : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.employeeRegistration,
      name: 'employee-registration',
      builder: (context, state) => RegistrationPage(
        isOwner: false,
        invitationToken: state.extra is InvitationLoginIntent
            ? (state.extra! as InvitationLoginIntent).token
            : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: AppRoutes.join,
      name: 'join',
      builder: (context, state) => const JoinOrganizationPage(),
    ),
    GoRoute(
      path: AppRoutes.requests,
      name: 'requests',
      builder: (context, state) => const JoinRequestsPage(),
    ),
    GoRoute(
      path: AppRoutes.pending,
      name: 'pending',
      builder: (context, state) => const PendingApprovalPage(),
    ),
    GoRoute(
      path: AppRoutes.invitation,
      name: 'invitation',
      builder: (context, state) => AcceptInvitationPage(
        initialToken: state.extra is String ? state.extra as String : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.employees,
      name: 'employees',
      builder: (context, state) => const EmployeesPage(),
    ),
    GoRoute(
      path: AppRoutes.ownerJoinRequests,
      name: 'owner-join-requests',
      builder: (context, state) => const OwnerJoinRequestsPage(),
    ),
    GoRoute(
      path: AppRoutes.ownerJoinRequestDetail,
      name: 'owner-join-request-detail',
      builder: (context, state) => OwnerJoinRequestDetailPage(
        requestId: state.pathParameters['requestId']!,
        initialRequest: state.extra is JoinRequestEntity
            ? state.extra! as JoinRequestEntity
            : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.inviteEmployee,
      name: 'invite-employee',
      builder: (context, state) => const InviteEmployeePage(),
    ),
    GoRoute(
      path: AppRoutes.employeeEdit,
      name: 'employee-edit',
      builder: (context, state) =>
          EditEmployeePage(employeeId: state.pathParameters['employeeId']!),
    ),
    GoRoute(
      path: AppRoutes.employeeDetail,
      name: 'employee-detail',
      builder: (context, state) =>
          EmployeeDetailPage(employeeId: state.pathParameters['employeeId']!),
    ),
    GoRoute(
      path: AppRoutes.organizationSetup,
      name: 'organization-setup',
      builder: (context, state) => const EditOrganizationPage(isSetup: true),
    ),
    GoRoute(
      path: AppRoutes.editOrganization,
      name: 'edit-organization',
      builder: (context, state) => const EditOrganizationPage(),
    ),
    GoRoute(
      path: AppRoutes.schedule,
      name: 'schedule',
      builder: (context, state) => context.read<AuthBloc>().state.isOwner
          ? const SchedulePage()
          : const EmployeeMySchedulePage(),
    ),
    GoRoute(
      path: AppRoutes.attendance,
      name: 'attendance',
      builder: (context, state) => const AttendancePlaceholderPage(),
    ),
    GoRoute(
      path: AppRoutes.myScheduleDetail,
      name: 'my-schedule-detail',
      builder: (context, state) => EmployeeScheduleDetailPage(
        assignmentId: state.pathParameters['assignmentId']!,
      ),
    ),
    GoRoute(
      path: AppRoutes.scheduleCreate,
      name: 'schedule-create',
      builder: (context, state) => ManageSchedulePage(
        selectedDate:
            state.uri.queryParameters['date'] ??
            DateTime.now().toIso8601String().substring(0, 10),
        initialShiftId: state.uri.queryParameters['shiftId'],
      ),
    ),
    GoRoute(
      path: AppRoutes.scheduleManage,
      name: 'schedule-manage',
      builder: (context, state) => ManageSchedulePage(
        selectedDate:
            state.uri.queryParameters['date'] ??
            DateTime.now().toIso8601String().substring(0, 10),
        initialShiftId: state.uri.queryParameters['shiftId'],
        editingSchedules: switch (state.extra) {
          final List<ScheduleEntity> schedules => schedules,
          final ScheduleEntity schedule => [schedule],
          _ => const [],
        },
      ),
    ),
    GoRoute(
      path: AppRoutes.scheduleEdit,
      name: 'schedule-edit',
      builder: (context, state) {
        final extra = state.extra;
        final schedules = extra is List<ScheduleEntity>
            ? extra
            : [extra as ScheduleEntity];
        final schedule = schedules.first;
        return ManageSchedulePage(
          selectedDate: schedule.workDate.toIso8601String().substring(0, 10),
          editingSchedules: schedules,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.shifts,
      name: 'shifts',
      builder: (context, state) => const ShiftsPage(),
    ),
    GoRoute(
      path: AppRoutes.shiftCreate,
      name: 'shift-create',
      builder: (context, state) => ShiftFormPage(
        organizationId: context.read<AuthBloc>().state.organizationId!,
      ),
    ),
    GoRoute(
      path: AppRoutes.shiftEdit,
      name: 'shift-edit',
      builder: (context, state) => ShiftFormPage(
        organizationId: context.read<AuthBloc>().state.organizationId!,
        shift: state.extra as ShiftEntity,
      ),
    ),
    GoRoute(
      path: AppRoutes.scheduleDetail,
      name: 'schedule-detail',
      builder: (context, state) => ScheduleDetailPage(
        assignmentId: state.pathParameters['assignmentId']!,
        group: state.extra as List<ScheduleEntity>?,
      ),
    ),
    GoRoute(
      path: AppRoutes.more,
      name: 'more',
      builder: (context, state) => const MorePage(),
    ),
    GoRoute(
      path: AppRoutes.editProfile,
      name: 'edit-profile',
      builder: (context, state) => const EditProfilePage(),
    ),
    GoRoute(
      path: AppRoutes.team,
      name: 'team',
      builder: (context, state) => const PermissionPage(),
    ),
    GoRoute(
      path: AppRoutes.permission,
      name: 'permission',
      builder: (context, state) => const PermissionPage(),
    ),
  ],
  errorBuilder: (context, state) => RouteNotFoundPage(
    onReturn: () => authBloc.state.hasVerifiedSession
        ? _landingPath(authBloc.state)
        : AppRoutes.welcome,
  ),
);

class RouteNotFoundPage extends StatelessWidget {
  const RouteNotFoundPage({super.key, required this.onReturn});

  final String Function() onReturn;

  @override
  Widget build(context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Halaman tidak ditemukan.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => GoRouter.of(context).go(onReturn()),
            child: const Text('Kembali'),
          ),
        ],
      ),
    ),
  );
}
