import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/widgets/gawen_time_field.dart';

void main() {
  testWidgets('time field opens picker and updates formatted value', (
    tester,
  ) async {
    TimeOfDay? value;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            child: GawenTimeField(
              label: 'Jam Mulai',
              value: value,
              onChanged: (next) => value = next,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pilih waktu'), findsOneWidget);
    await tester.tap(find.text('Pilih waktu'));
    await tester.pumpAndSettle();

    expect(find.text('JAM'), findsOneWidget);
    expect(find.text('MENIT'), findsOneWidget);
    expect(find.text('00'), findsNWidgets(2));

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    expect(value, const TimeOfDay(hour: 0, minute: 0));
    expect(find.text('00:00'), findsOneWidget);
  });
}
