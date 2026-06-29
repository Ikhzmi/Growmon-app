import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Helper class untuk mendapatkan label dan warna status gizi
class StatusHelper {
  StatusHelper._();

  /// Mendapatkan label untuk status gizi BB/PB
  static String getGiziLabel(double zscore) {
    if (zscore < -3) return 'Gizi Buruk';
    if (zscore < -2) return 'Gizi Kurang';
    if (zscore <= 1) return 'Gizi Baik';
    if (zscore <= 2) return 'Berisiko Gizi Lebih';
    if (zscore <= 3) return 'Gizi Lebih';
    return 'Obesitas';
  }

  /// Mendapatkan warna teks untuk status gizi BB/PB
  static Color getGiziColor(double zscore) {
    if (zscore < -3) return AppColors.primary; // Pink
    if (zscore < -2) return AppColors.amberDark; // Orange
    if (zscore <= 1) return AppColors.sageDark; // Hijau
    if (zscore <= 2) return AppColors.amberDark; // Orange
    return AppColors.primary; // Pink
  }

  /// Mendapatkan warna background untuk status gizi BB/PB
  static Color getGiziBgColor(double zscore) {
    if (zscore < -3) return AppColors.primaryContainer;
    if (zscore < -2) return AppColors.amber;
    if (zscore <= 1) return AppColors.sage;
    if (zscore <= 2) return AppColors.amber;
    return AppColors.primaryContainer;
  }

  static String getBBULabel(double zscore) {
    if (zscore < -3) return 'Berat Badan Sangat Kurang';
    if (zscore < -2) return 'Berat Badan Kurang';
    if (zscore <= 1) return 'Berat Badan Normal';
    return 'Risiko Berat Badan Lebih';
  }

  /// Mendapatkan warna teks untuk status BB/U
  static Color getBBUColor(double zscore) {
    if (zscore < -3) return AppColors.primary; // Pink
    if (zscore < -2) return AppColors.amberDark; // Orange
    if (zscore <= 1) return AppColors.sageDark; // Hijau
    return AppColors.amberDark; // Orange
  }

  /// Mendapatkan warna background untuk status BB/U
  static Color getBBUBgColor(double zscore) {
    if (zscore < -3) return AppColors.primaryContainer;
    if (zscore < -2) return AppColors.amber;
    if (zscore <= 1) return AppColors.sage;
    return AppColors.amber;
  }

  static String getPBULabel(double zscore) {
    if (zscore < -3) return 'Sangat Pendek';
    if (zscore < -2) return 'Pendek (Stunted)';
    if (zscore <= 3) return 'Normal';
    return 'Tinggi';
  }

  /// Mendapatkan warna teks untuk status PB/U atau TB/U
  static Color getPBUColor(double zscore) {
    if (zscore < -3) return AppColors.primary; // Pink
    if (zscore < -2) return AppColors.amberDark; // Orange
    if (zscore <= 3) return AppColors.sageDark; // Hijau
    return AppColors.sageDark; // Hijau
  }

  /// Mendapatkan warna background untuk status PB/U atau TB/U
  static Color getPBUBgColor(double zscore) {
    if (zscore < -3) return AppColors.primaryContainer;
    if (zscore < -2) return AppColors.amber;
    if (zscore <= 3) return AppColors.sage;
    return AppColors.sage;
  }

  /// Mendapatkan label untuk interpretasi KPSP
  static String getKPSPLabel(String code) {
    switch (code) {
      case 'appropriate':
        return 'Sesuai';
      case 'doubtful':
        return 'Meragukan';
      case 'deviation':
        return 'Penyimpangan';
      default:
        return 'Tidak Diketahui';
    }
  }

  /// Mendapatkan warna teks untuk interpretasi KPSP
  static Color getKPSPColor(String code) {
    switch (code) {
      case 'appropriate':
        return AppColors.sageDark; // Hijau
      case 'doubtful':
        return AppColors.amberDark; // Orange
      case 'deviation':
        return AppColors.primary; // Pink
      default:
        return AppColors.muted;
    }
  }

  /// Mendapatkan warna background untuk interpretasi KPSP
  static Color getKPSPBgColor(String code) {
    switch (code) {
      case 'appropriate':
        return AppColors.sage;
      case 'doubtful':
        return AppColors.amber;
      case 'deviation':
        return AppColors.primaryContainer;
      default:
        return AppColors.blush;
    }
  }
}