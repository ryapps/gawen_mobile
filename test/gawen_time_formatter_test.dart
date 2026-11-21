import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/utils/gawen_time_formatter.dart';

void main() {
  group('GawenTimeFormatter.format24Hour', () {
    test('formats 24-hour times without an AM/PM suffix', () {
      expect(GawenTimeFormatter.format24Hour('00:00'), '00:00');
      expect(GawenTimeFormatter.format24Hour('12:05'), '12:05');
      expect(GawenTimeFormatter.format24Hour('23:59:30'), '23:59');
      expect(GawenTimeFormatter.format24Hour('8:03'), '08:03');
    });

    test('returns the fallback for invalid times', () {
      expect(GawenTimeFormatter.format24Hour(null), '--:--');
      expect(GawenTimeFormatter.format24Hour('24:00'), '--:--');
      expect(GawenTimeFormatter.format24Hour('08:60'), '--:--');
      expect(GawenTimeFormatter.format24Hour('not-a-time'), '--:--');
    });
  });
}
