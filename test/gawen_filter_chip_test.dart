import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/widgets/gawen_filter_chip.dart';

void main() {
  testWidgets('GawenFilterChip renders selection and reports taps', (
    tester,
  ) async {
    var selectedValue = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GawenFilterChip(
            label: 'Aktif',
            selected: false,
            onSelected: (selected) => selectedValue = selected,
          ),
        ),
      ),
    );

    final chip = tester.widget<ChoiceChip>(find.byType(ChoiceChip));
    expect(chip.selected, isFalse);

    await tester.tap(find.text('Aktif'));
    expect(selectedValue, isTrue);
  });
}
