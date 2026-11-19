import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:frontend/modules/schedule/presentation/widgets/schedule_date_selector.dart';

void main() {
  testWidgets('month selector remains month-only', (tester) async {
    DateTime? selectedDate;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          // ignore: deprecated_member_use
          return MaterialUiCompatibilityBridge(child: child!);
        },
        home: Scaffold(
          body: ScheduleDateSelector(
            date: DateTime(2026, 11, 17),
            onPrevious: () {},
            onNext: () {},
            onSelect: () {},
            onDateSelected: (date) => selectedDate = date,
          ),
        ),
      ),
    );

    await tester.tap(find.text('November 2026'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih bulan'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(selectedDate, isNull);
  });
}
