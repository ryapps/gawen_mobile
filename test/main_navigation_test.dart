import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/router/route_names.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/core/widgets/main_navigation.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('owner navigation renders the active top spotlight on white', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          bottomNavigationBar: MainNavigation(
            isOwner: true,
            currentPath: AppRoutes.schedule,
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Karyawan'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);

    final bar = tester.widget<Container>(
      find.byKey(const ValueKey('main-navigation-bar')),
    );
    expect((bar.decoration! as BoxDecoration).color, GawenColors.surface);

    final indicatorRect = tester.getRect(
      find.byKey(const ValueKey('navigation-indicator')),
    );
    final spotlightRect = tester.getRect(
      find.byKey(const ValueKey('navigation-spotlight')),
    );
    final iconRect = tester.getRect(
      find.byKey(const ValueKey('navigation-icon-Jadwal')),
    );
    expect(indicatorRect.width, 50);
    expect(indicatorRect.height, 3);
    expect(spotlightRect.width, indicatorRect.width);
    expect(spotlightRect.height, 21);
    expect(indicatorRect.center.dx, closeTo(iconRect.center.dx, 0.1));
    expect(spotlightRect.center.dx, closeTo(iconRect.center.dx, 0.1));
    expect(spotlightRect.top, indicatorRect.bottom);
    expect(spotlightRect.bottom, closeTo(iconRect.top, 0.1));

    final spotlight = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('navigation-spotlight')),
    );
    final gradient =
        (spotlight.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);
    expect(gradient.colors, [
      GawenColors.primary.withValues(alpha: 0.20),
      GawenColors.primary.withValues(alpha: 0.16),
      GawenColors.primary.withValues(alpha: 0.11),
      GawenColors.primary.withValues(alpha: 0.06),
      Colors.transparent,
    ]);
    expect(gradient.stops, [0, 0.22, 0.48, 0.74, 1]);

    final selectedSemantics = tester.widget<Semantics>(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == 'Jadwal',
      ),
    );
    expect(selectedSemantics.properties.selected, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('employee role has the four requested destinations', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          bottomNavigationBar: MainNavigation(
            isOwner: false,
            currentPath: AppRoutes.home,
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Absensi'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Lainnya'), findsNothing);
    expect(find.text('Karyawan'), findsNothing);
  });

  testWidgets('active indicator animates horizontally between tabs', (
    tester,
  ) async {
    var selectedPath = AppRoutes.home;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: MainNavigation(
              isOwner: true,
              currentPath: selectedPath,
            ),
            body: TextButton(
              onPressed: () =>
                  setState(() => selectedPath = AppRoutes.schedule),
              child: const Text('Select schedule'),
            ),
          ),
        ),
      ),
    );

    final finder = find.byKey(const ValueKey('navigation-indicator'));
    final startX = tester.getRect(finder).center.dx;
    await tester.tap(find.text('Select schedule'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    final middleX = tester.getRect(finder).center.dx;
    expect(middleX, greaterThan(startX));

    await tester.pump(const Duration(milliseconds: 160));
    final endX = tester.getRect(finder).center.dx;
    expect(endX, greaterThan(middleX));
    expect(
      endX,
      closeTo(
        tester
            .getRect(find.byKey(const ValueKey('navigation-icon-Jadwal')))
            .center
            .dx,
        0.1,
      ),
    );
  });

  testWidgets('tapping an item replaces the current destination', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        for (final path in [
          AppRoutes.home,
          AppRoutes.employees,
          AppRoutes.schedule,
          AppRoutes.more,
        ])
          GoRoute(
            path: path,
            builder: (context, state) => Scaffold(
              body: Text(state.uri.path),
              bottomNavigationBar: MainNavigation(
                isOwner: true,
                currentPath: state.uri.path,
              ),
            ),
          ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('Jadwal'));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, AppRoutes.schedule);
    expect(find.text(AppRoutes.schedule), findsOneWidget);
  });
}
