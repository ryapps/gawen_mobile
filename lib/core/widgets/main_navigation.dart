import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../router/route_names.dart';
import '../theme/app_theme.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({
    super.key,
    required this.isOwner,
    required this.currentPath,
  });

  final bool isOwner;
  final String currentPath;

  static const _animationDuration = Duration(milliseconds: 280);
  static const _navigationHeight = 66.0;
  static const _indicatorWidth = 70.0;
  static const _spotlightHeight = 25.0;
  static final _pendingStartIndex = <bool, int>{};

  static int _selectedIndex(bool isOwner, String currentPath) {
    final paths = [
      AppRoutes.home,
      if (isOwner) ...[
        AppRoutes.employees,
        AppRoutes.schedule,
        AppRoutes.more,
      ] else ...[
        AppRoutes.schedule,
        AppRoutes.attendance,
        AppRoutes.more,
      ],
    ];
    final selectedPath = currentPath == AppRoutes.team
        ? AppRoutes.home
        : currentPath;
    return paths.indexOf(selectedPath);
  }

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int _displayedIndex;

  int get _targetIndex =>
      MainNavigation._selectedIndex(widget.isOwner, widget.currentPath);

  @override
  void initState() {
    super.initState();
    _displayedIndex =
        MainNavigation._pendingStartIndex.remove(widget.isOwner) ??
        _targetIndex;
    if (_displayedIndex != _targetIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _displayedIndex = _targetIndex);
      });
    }
  }

  @override
  void didUpdateWidget(covariant MainNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentPath != widget.currentPath ||
        oldWidget.isOwner != widget.isOwner) {
      _displayedIndex = _targetIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (path: AppRoutes.home, label: 'Home', icon: CupertinoIcons.house),
      if (widget.isOwner)
        (
          path: AppRoutes.employees,
          label: 'Karyawan',
          icon: CupertinoIcons.person_2,
        ),
      (
        path: AppRoutes.schedule,
        label: 'Jadwal',
        icon: CupertinoIcons.calendar,
      ),
      if (!widget.isOwner)
        (
          path: AppRoutes.attendance,
          label: 'Absensi',
          icon: CupertinoIcons.checkmark_circle,
        ),
      (
        path: AppRoutes.more,
        label: widget.isOwner ? 'Lainnya' : 'Profil',
        icon: widget.isOwner
            ? CupertinoIcons.ellipsis_circle
            : CupertinoIcons.person_crop_circle,
      ),
    ];
    final selectedPath = widget.currentPath == AppRoutes.team
        ? AppRoutes.home
        : widget.currentPath;
    return Container(
      key: const ValueKey('main-navigation-bar'),
      decoration: const BoxDecoration(
        color: GawenColors.surface,
        border: Border(top: BorderSide(color: GawenColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MainNavigation._navigationHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / items.length;

              return Stack(
                children: [
                  Row(
                    children: [
                      for (final item in items)
                        Expanded(
                          child: _NavigationItem(
                            label: item.label,
                            icon: item.icon,
                            selected: items.indexOf(item) == _displayedIndex,
                            onTap: () {
                              if (item.path != selectedPath) {
                                MainNavigation._pendingStartIndex[widget
                                        .isOwner] =
                                    _targetIndex;
                                context.pushReplacement(item.path);
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                  if (_displayedIndex >= 0) ...[
                    AnimatedPositioned(
                      duration: MainNavigation._animationDuration,
                      curve: Curves.easeInOut,
                      top: 0,
                      left:
                          itemWidth * _displayedIndex +
                          (itemWidth - MainNavigation._indicatorWidth) / 2,
                      width: MainNavigation._indicatorWidth,
                      height: 3,
                      child: const DecoratedBox(
                        key: ValueKey('navigation-indicator'),
                        decoration: BoxDecoration(
                          color: GawenColors.primary,
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: MainNavigation._animationDuration,
                      curve: Curves.easeInOut,
                      top: 3,
                      left:
                          itemWidth * _displayedIndex +
                          (itemWidth - MainNavigation._indicatorWidth) / 2,
                      width: MainNavigation._indicatorWidth,
                      height: MainNavigation._spotlightHeight,
                      child: DecoratedBox(
                        key: const ValueKey('navigation-spotlight'),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              GawenColors.primary.withValues(alpha: 0.20),
                              GawenColors.primary.withValues(alpha: 0.16),
                              GawenColors.primary.withValues(alpha: 0.11),
                              GawenColors.primary.withValues(alpha: 0.06),
                              Colors.transparent,
                            ],
                            stops: [0, 0.22, 0.48, 0.74, 1],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? GawenColors.primary : GawenColors.muted;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 3),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                AnimatedTheme(
                  data: Theme.of(
                    context,
                  ).copyWith(iconTheme: IconThemeData(color: color, size: 23)),
                  duration: MainNavigation._animationDuration,
                  curve: Curves.easeInOut,
                  child: Icon(
                    icon,
                    key: ValueKey('navigation-icon-$label'),
                    size: 23,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: MainNavigation._animationDuration,
                  curve: Curves.easeInOut,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    height: 1.15,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
