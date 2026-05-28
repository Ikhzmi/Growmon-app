import 'package:intl/intl.dart';

/// Utilities untuk kalkulasi usia dan format tanggal
class AppDateUtils {
  AppDateUtils._();

  /// Hitung usia anak dalam bulan dari tanggal lahir hingga referensi (default: hari ini)
  static int calculateAgeMonths(DateTime birthDate, {DateTime? reference}) {
    final ref = reference ?? DateTime.now();
    int months =
        (ref.year - birthDate.year) * 12 + (ref.month - birthDate.month);
    // Jika hari saat ini >= hari lahir, tidak kurang bulan
    if (ref.day < birthDate.day) months--;
    return months < 0 ? 0 : months;
  }

  /// Hitung usia dalam tahun dan sisa bulan
  static ({int years, int months}) calculateAgeDetailed(
    DateTime birthDate, {
    DateTime? reference,
  }) {
    final ref = reference ?? DateTime.now();
    final totalMonths = calculateAgeMonths(birthDate, reference: ref);
    return (years: totalMonths ~/ 12, months: totalMonths % 12);
  }

  /// Format tanggal → "12 Januari 2024"
  static String formatDateLong(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
  }

  /// Format tanggal → "12/01/2024"
  static String formatDateShort(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Format tanggal → "Jan 2024"
  static String formatMonthYear(DateTime date) {
    return DateFormat('MMM yyyy', 'id_ID').format(date);
  }

  /// String usia relatif → "12 bulan" atau "1 tahun 2 bulan"
  static String ageLabel(DateTime birthDate, {DateTime? reference}) {
    final age = calculateAgeDetailed(birthDate, reference: reference);
    if (age.years == 0) {
      return '${age.months} bulan';
    } else if (age.months == 0) {
      return '${age.years} tahun';
    }
    return '${age.years} tahun ${age.months} bulan';
  }

  /// Dapatkan kelompok KPSP terdekat ≤ usia aktual
  /// Kelompok valid: 6, 9, 12, 15, 18, 21, 24
  static int getKpspAgeGroup(int ageMonths) {
    const groups = [6, 9, 12, 15, 18, 21, 24];
    int result = 6;
    for (final g in groups) {
      if (ageMonths >= g) result = g;
    }
    return result;
  }
}
