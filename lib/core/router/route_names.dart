abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const ownerRegistration = '/register/owner';
  static const employeeRegistration = '/register/employee';
  static const home = '/home';
  static const join = '/join';
  static const requests = '/requests';
  static const pending = '/pending';
  static const invitation = '/invitation';
  static const employees = '/employees';
  static const employeeDetail = '/employees/:employeeId';
  static const employeeEdit = '/employees/:employeeId/edit';
  static const inviteEmployee = '/employees/invite';
  static const ownerJoinRequests = '/join-requests';
  static const ownerJoinRequestDetail = '/join-requests/:requestId';
  static const organization = '/organization';
  static const organizationSetup = '/organization/setup';
  static const editOrganization = '/organization/edit';
  static const schedule = '/schedule';
  static const attendance = '/attendance';
  static const myScheduleDetail = '/my-schedule/:assignmentId';
  static const scheduleCreate = '/schedule/create';
  static const scheduleManage = '/schedule/manage';
  static const scheduleDetail = '/schedule/:assignmentId';
  static const scheduleEdit = '/schedule/:assignmentId/edit';
  static const shifts = '/schedule/shifts';
  static const shiftCreate = '/schedule/shifts/create';
  static const shiftEdit = '/schedule/shifts/:shiftId/edit';
  static const more = '/more';
  static const editProfile = '/profile/edit';
  static const team = '/team';
  static const permission = '/permission';

  static String employeeDetailPath(String employeeId) =>
      '/employees/${Uri.encodeComponent(employeeId)}';
  static String employeeEditPath(String employeeId) =>
      '${employeeDetailPath(employeeId)}/edit';
  static String ownerJoinRequestDetailPath(String requestId) =>
      '/join-requests/${Uri.encodeComponent(requestId)}';
  static String shiftEditPath(String shiftId) =>
      '/schedule/shifts/${Uri.encodeComponent(shiftId)}/edit';

  static String scheduleCreatePath(String date, {String? shiftId}) =>
      '$scheduleCreate?date=${Uri.encodeQueryComponent(date)}'
      '${shiftId == null ? '' : '&shiftId=${Uri.encodeQueryComponent(shiftId)}'}';

  static String scheduleManagePath(String date, {required String shiftId}) =>
      '$scheduleManage?date=${Uri.encodeQueryComponent(date)}'
      '&shiftId=${Uri.encodeQueryComponent(shiftId)}';

  static String scheduleDetailPath(String assignmentId) =>
      '/schedule/${Uri.encodeComponent(assignmentId)}';

  static String myScheduleDetailPath(String assignmentId) =>
      '/my-schedule/${Uri.encodeComponent(assignmentId)}';

  static String scheduleEditPath(String assignmentId) =>
      '${scheduleDetailPath(assignmentId)}/edit';
}

String? safeAuthReturnPath(String? path) => switch (path) {
  AppRoutes.home ||
  AppRoutes.join ||
  AppRoutes.requests ||
  AppRoutes.pending => path,
  _ => null,
};

class InvitationLoginIntent {
  const InvitationLoginIntent(this.token);

  final String token;
}
