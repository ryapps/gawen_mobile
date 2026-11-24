import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/widgets/gawen_dropdown_menu.dart';

void main() {
  testWidgets('GawenDropdownMenu renders options and reports selection', (
    tester,
  ) async {
    String? selectedValue;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GawenDropdownMenu<String>(
            label: 'Status',
            hintText: 'Pilih status',
            entries: const [
              DropdownMenuEntry(value: 'draft', label: 'Draf'),
              DropdownMenuEntry(value: 'published', label: 'Publish'),
            ],
            onSelected: (value) => selectedValue = value,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publish').last);
    await tester.pumpAndSettle();

    expect(selectedValue, 'published');
    expect(find.text('Status'), findsOneWidget);
  });

  testWidgets('GawenDropdownMenu participates in form validation', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: GawenDropdownMenu<String>(
              label: 'Jenis',
              entries: const [DropdownMenuEntry(value: 'one', label: 'Satu')],
              onSelected: (_) {},
              validator: (value) => value == null ? 'Wajib dipilih.' : null,
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Wajib dipilih.'), findsOneWidget);
  });
}
