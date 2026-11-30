import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/core/widgets/app_bar.dart';
import 'package:frontend/modules/more/presentation/widgets/more_menu.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/gawen_avatar.dart';
import '../../../../core/widgets/gawen_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/widgets/main_navigation.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Kamu perlu masuk kembali untuk menggunakan akun ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: GawenColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<AuthBloc>().add(const LogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    return GawenPage(
      appBar: GawenAppBar(
        title: auth.isOwner ? 'Lainnya' : 'Profil',
        subtitle: 'Profil & pengaturan akun',
        action: IconButton(
          icon: const Icon(CupertinoIcons.gear_solid),
          onPressed: () => {},
        ),
      ),
      bottomNavigationBar: MainNavigation(
        isOwner: auth.isOwner,
        currentPath: AppRoutes.more,
      ),
      scrollable: false,
      padding: EdgeInsets.symmetric(horizontal: GawenSpacing.pageHorizontal),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.5, 1.0],
                colors: [
                  GawenColors.primary,
                  GawenColors.primary.withValues(alpha: 0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                GawenAvatar(imageUrl: auth.user?.photoProfile, size: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.userName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: GawenColors.primarySoft,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        auth.userEmail,
                        style: const TextStyle(
                          fontSize: 14,
                          color: GawenColors.primarySoft,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Padding(
                    padding: const EdgeInsets.only(left: 2),
                    child: Image.asset(
                      'assets/icons/edit-user.png',
                      width: 24,
                      height: 24,
                    ),
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: GawenColors.primarySoft,
                    foregroundColor: GawenColors.text,
                    padding: const EdgeInsets.all(10),
                    shape: CircleBorder(eccentricity: 0.5),
                  ),
                  onPressed: () => context.push(AppRoutes.editProfile),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          MoreMenu(
            title: 'Keamanan Akun',
            icon: Icon(CupertinoIcons.shield, color: GawenColors.primary),
            subtitle: 'Lindungi akun Anda',
            onTap: () => {},
          ),

          if (auth.isOwner) ...[
            const SizedBox(height: 12),
            MoreMenu(
              title: 'Pengaturan Perusahaan',
              icon: Image.asset(
                'assets/icons/building.png',
                width: 24,
                height: 24,
                color: GawenColors.primary,
              ),
              subtitle: 'Ubah informasi dan profil usaha',
              onTap: () => context.push(AppRoutes.editOrganization),
            ),
          ],

          const SizedBox(height: 20),

          MoreMenu(
            title: 'Notifikasi',
            icon: Icon(CupertinoIcons.bell, color: GawenColors.primary),
            subtitle: 'Kelola notifikasi aplikasi',
            onTap: () => {},
          ),

          const SizedBox(height: 20),

          MoreMenu(
            title: 'Bantuan & Dukungan',
            icon: Icon(
              CupertinoIcons.question_circle,
              color: GawenColors.primary,
            ),
            subtitle: 'Pusat bantuan dan dukungan',
            onTap: () => {},
          ),

          const SizedBox(height: 20),

          MoreMenu(
            title: 'Tentang Aplikasi',
            icon: Icon(CupertinoIcons.info, color: GawenColors.primary),
            subtitle: 'Informasi versi dan pembaruan',
            onTap: () => {},
          ),

          const SizedBox(height: 20),

          MoreMenu(
            title: 'Keluar Akun',
            icon: Icon(
              CupertinoIcons.arrow_turn_up_right,
              color: GawenColors.error,
            ),
            subtitle: 'Log out dari aplikasi',
            onTap: () => _confirmLogout(context),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
