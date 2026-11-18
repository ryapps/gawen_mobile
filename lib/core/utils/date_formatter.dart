abstract final class GawenDateFormatter {
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const _weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static String apiDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String longDate(DateTime date) =>
      '${date.day} ${month(date)} ${date.year}';

  static String month(DateTime date) => _months[date.month - 1];

  static String monthName(int month) => _months[month - 1];

  static String weekday(DateTime date) => _weekdays[date.weekday - 1];
}
