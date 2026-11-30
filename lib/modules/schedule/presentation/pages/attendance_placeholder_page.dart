import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/gawen_empty_state.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../../core/widgets/main_navigation.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';

class AttendancePlaceholderPage extends StatelessWidget {
  const AttendancePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    return GawenPage(
      appBar: const GawenAppBar(title: 'Absensi', subtitle: 'Kehadiran kerja'),
      bottomNavigationBar: MainNavigation(
        isOwner: auth.isOwner,
        currentPath: AppRoutes.attendance,
      ),
      child: const Center(
        child: GawenEmptyState(
          title: 'Fitur absensi belum tersedia',
          description: 'Informasi absensi akan tersedia pada tahap berikutnya.',
          icon: CupertinoIcons.checkmark_circle,
        ),
      ),
    );
  }
}
