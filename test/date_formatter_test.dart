import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/utils/date_formatter.dart';

void main() {
  final date = DateTime(2026, 11, 16);

  test('formats API date without timezone conversion', () {
    expect(GawenDateFormatter.apiDate(date), '2026-11-16');
  });

  test('formats Indonesian long date', () {
    expect(GawenDateFormatter.longDate(date), '16 November 2026');
  });

  test('formats Indonesian month and weekday', () {
    expect(GawenDateFormatter.month(date), 'November');
    expect(GawenDateFormatter.weekday(date), 'Senin');
  });
}
