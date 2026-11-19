import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/utils/gawen_date_picker.dart';

void main() {
  testWidgets('date picker confirms a date without a time component', (
    tester,
  ) async {
    DateTime? selectedDate;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              selectedDate = await showGawenDatePicker(
                context,
                initialDate: DateTime(2026, 11, 17),
              );
            },
            child: const Text('Pilih tanggal'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pilih tanggal'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih'), findsOneWidget);

    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(selectedDate, DateTime(2026, 11, 17));
  });
}
