import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/gawen_toast.dart';
import 'modules/auth/data/auth_repository.dart';
import 'modules/auth/presentation/bloc/auth_bloc.dart';
import 'modules/employee/data/employee_repository.dart';
import 'modules/employee/presentation/bloc/employee_bloc.dart';
import 'modules/invitation/data/invitation_repository.dart';
import 'modules/invitation/presentation/bloc/invitation_bloc.dart';
import 'modules/organization/data/organization_repository.dart';
import 'modules/organization/presentation/bloc/organization_bloc.dart';
import 'modules/regions/data/region_repository.dart';
import 'modules/regions/presentation/bloc/region_bloc.dart';
import 'modules/shift/data/shift_repository.dart';
import 'modules/shift/presentation/bloc/shift_bloc.dart';
import 'modules/schedule/data/schedule_repository.dart';
import 'modules/schedule/presentation/bloc/schedule_bloc.dart';
import 'modules/schedule/presentation/bloc/my_schedule_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await AppConfig.load();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(AuthRepository())),
        BlocProvider(create: (_) => OrganizationBloc(OrganizationRepository())),
        BlocProvider(create: (_) => RegionBloc(RegionRepository())),
        BlocProvider(create: (_) => EmployeeBloc(EmployeeRepository())),
        BlocProvider(create: (_) => InvitationBloc(InvitationRepository())),
        BlocProvider(create: (_) => ShiftBloc(ShiftRepository())),
        RepositoryProvider(create: (_) => ScheduleRepository()),
        BlocProvider(
          create: (context) => ScheduleBloc(context.read<ScheduleRepository>()),
        ),
        BlocProvider(
          create: (context) =>
              MyScheduleBloc(context.read<ScheduleRepository>()),
        ),
      ],
      child: const GawenApp(),
    ),
  );
}

class GawenApp extends StatefulWidget {
  const GawenApp({super.key});

  @override
  State<GawenApp> createState() => _GawenAppState();
}

class _GawenAppState extends State<GawenApp> {
  late final AuthRouterRefresh _routerRefresh;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final authBloc = context.read<AuthBloc>();
    _routerRefresh = AuthRouterRefresh(authBloc);
    _router = createAppRouter(authBloc, _routerRefresh);
  }

  @override
  void dispose() {
    _router.dispose();
    _routerRefresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == AuthStatus.unauthenticated,
      listener: (context, state) {
        context.read<OrganizationBloc>().add(
          const OrganizationStateResetRequested(),
        );
        context.read<EmployeeBloc>().add(const EmployeeStateResetRequested());
        context.read<InvitationBloc>().add(
          const InvitationStateResetRequested(),
        );
        if (state.message != null) {
          GawenToast.error(context, message: state.message!);
        }
      },
      child: MaterialApp.router(
        title: 'Gawen',
        debugShowCheckedModeBanner: false,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}
