import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/widgets/gawen_time_field.dart';

void main() {
  testWidgets('time field opens picker and updates formatted value', (
    tester,
  ) async {
    TimeOfDay? value;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Form(
              child: GawenTimeField(
                label: 'Jam Mulai',
                value: value,
                onChanged: (next) => setState(() => value = next),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pilih waktu'), findsWidgets);
    await tester.tap(find.text('Pilih waktu').first);
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoPicker), findsWidgets);
    await tester.drag(find.byType(CupertinoPicker).first, const Offset(0, -50));
    await tester.pumpAndSettle();

    expect(value, isNotNull);
    final formattedValue =
        '${value!.hour.toString().padLeft(2, '0')}:'
        '${value!.minute.toString().padLeft(2, '0')}';
    expect(find.text(formattedValue), findsOneWidget);
  });
}
