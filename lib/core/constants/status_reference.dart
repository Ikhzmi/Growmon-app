/// =============================================================================
/// DOKUMENTASI STATUS GIZI - GROWMON APP
/// Versi: 2.0
/// Dibuat: 2024
/// =============================================================================
///
/// File ini berisi dokumentasi lengkap semua status gizi yang digunakan
/// dalam aplikasi Growmon. Setiap status memiliki aturan Z-score yang
/// spesifik berdasarkan standar WHO.
///
/// =============================================================================
/// KATEGORI WARNA
/// =============================================================================
///
/// | Simbol | Hex Code  | Nama   | Penggunaan                              |
/// |--------|-----------|--------|------------------------------------------|
/// | 🟢     | #4CAF50   | Hijau  | Status baik (Normal, Gizi Baik)         |
/// | 🟠     | #F57C00   | Orange | Status peringatan (Kurang, Berisiko)      |
/// | 🔴     | #E11D48   | Merah  | Status berat (Buruk) - Dashboard         |
/// | 💗     | #880E4F   | Pink   | Status berat - Result Screen             |
/// | ░      | #A07080   | Abu    | Data belum tersedia                      |
///
/// =============================================================================
/// STATUS GIZI (BB/PB atau BB/TB)
/// Berat Badan menurut Panjang/Tinggi Badan
/// =============================================================================
///
/// menggunakan Z-score BB/PB (Weight for Height/Length)
///
/// | Z-Score           | Label              | Warna Teks    | Background      |
/// |-------------------|--------------------|---------------|-----------------|
/// | Z < -3            | Gizi Buruk         | 💗 Pink       | #FFE4EC         |
/// | -3 ≤ Z < -2       | Gizi Kurang        | 🟠 Orange     | #F7E4BE         |
/// | -2 ≤ Z ≤ 1        | Gizi Baik          | 🟢 Hijau      | #D4E4D0         |
/// | 1 < Z ≤ 2         | Berisiko Gizi Lebih| 🟠 Orange     | #F7E4BE         |
/// | 2 < Z ≤ 3         | Gizi Lebih         | 💗 Pink       | #FFE4EC         |
/// | Z > 3             | Obesitas           | 💗 Pink       | #FFE4EC         |
///
/// Kode Status: 'normal', 'wasted', 'severelyWasted', 'possibleOverweight', 'overweight', 'obese'
///
/// =============================================================================
/// STATUS BERAT BADAN (BB/U)
/// Berat Badan menurut Umur
/// =============================================================================
///
/// Menggunakan Z-score BB/U (Weight for Age)
///
/// | Z-Score           | Label                     | Warna Teks    | Background      |
/// |-------------------|---------------------------|---------------|-----------------|
/// | Z ≤ -3            | Berat Badan Sangat Kurang | 💗 Pink       | #FFE4EC         |
/// | -3 < Z < -2       | Berat Badan Kurang       | 🟠 Orange     | #F7E4BE         |
/// | -2 ≤ Z ≤ 1        | Berat Badan Normal       | 🟢 Hijau      | #D4E4D0         |
/// | Z > 1             | Risiko Berat Badan Lebih  | 🟠 Orange     | #F7E4BE         |
///
/// Kode Status: 'normal', 'underweight', 'severelyUnderweight', 'overweight'
///
/// =============================================================================
/// STATUS TINGGI BADAN (PB/U atau TB/U)
/// Panjang/Tinggi Badan menurut Umur
/// =============================================================================
///
/// Menggunakan Z-score PB/U atau TB/U (Height/Length for Age)
///
/// | Z-Score           | Label              | Warna Teks    | Background      |
/// |-------------------|--------------------|---------------|-----------------|
/// | Z < -3            | Sangat Pendek      | 💗 Pink       | #FFE4EC         |
/// | -3 ≤ Z < -2       | Pendek (Stunted)  | 🟠 Orange     | #F7E4BE         |
/// | -2 ≤ Z ≤ 3        | Normal             | 🟢 Hijau      | #D4E4D0         |
/// | Z > 3             | Tinggi             | 🟢 Hijau      | #D4E4D0         |
///
/// Kode Status: 'normal', 'tall', 'stunted', 'severelyStunted'
///
/// =============================================================================
/// KPSP INTERPRETATION
/// Perkembangan Kognitif
/// =============================================================================
///
/// | Interpretation | Label       | Warna Teks    | Background      |
/// |----------------|-------------|---------------|-----------------|
/// | appropriate    | Sesuai      | 🟢 Hijau      | #D4E4D0         |
/// | doubtful       | Meragukan   | 🟠 Orange     | #F7E4BE         |
/// | deviation      | Penyimpangan| 💗 Pink       | #FFE4EC         |
///
/// =============================================================================
/// DASHBOARD - GRADIENT CARD
/// =============================================================================
///
/// | Kategori | Gradient (Mulai → Akhir) | Hex Color |
/// |----------|---------------------------|-----------|
/// | 🟢 Good  | #E8F5E9 → #C8E6C9        | Hijau muda |
/// | 🟠 Warning| #FFF3E0 → #FFE0B2        | Orange muda|
/// | 🔴 Severe| #FFEBEE → #FFCDD2        | Merah muda |
///
/// =============================================================================
/// GROWTH CHART - STATUS COLORS
/// =============================================================================
///
/// BB/Umur:
/// | Z-Score | Label                     | Warna     |
/// |----------|---------------------------|-----------|
/// | null     | Belum Ada Data            | #A07080   |
/// | Z < -3   | Berat Badan Sangat Kurang | 🔴 #E11D48|
/// | Z < -2   | Berat Badan Kurang        | 🟠 #F57C00|
/// | Z ≤ 1    | Berat Badan Normal        | 🟢 #4CAF50|
/// | Z > 1    | Risiko Berat Badan Lebih   | 🟠 #F57C00|
///
/// PB/Umur atau TB/Umur:
/// | Z-Score | Label                         | Warna     |
/// |----------|-------------------------------|-----------|
/// | null     | Belum Ada Data                | #A07080   |
/// | Z < -3   | Sangat Pendek (Severely Stunted)| 🔴 #E11D48|
/// | Z < -2   | Pendek (Stunted)              | 🟠 #F57C00|
/// | Z ≤ 3    | Tinggi Badan Normal            | 🟢 #4CAF50|
/// | Z > 3    | Tinggi                         | 🟢 #4CAF50|
///
/// BB/PB atau BB/TB:
/// | Z-Score | Label                     | Warna     |
/// |----------|---------------------------|-----------|
/// | null     | Belum Ada Data            | #A07080   |
/// | Z < -3   | Gizi Buruk (Severely Wasted)| 🔴 #E11D48|
/// | Z < -2   | Gizi Kurang (Wasted)      | 🟠 #F57C00|
/// | Z ≤ 1    | Gizi Baik (Normal)        | 🟢 #4CAF50|
/// | Z ≤ 2    | Berisiko Gizi Lebih       | 🟠 #F57C00|
/// | Z ≤ 3    | Gizi Lebih (Overweight)   | 🔴 #E11D48|
/// | Z > 3    | Obesitas                  | 🔴 #E11D48|
///
/// =============================================================================
/// CATATAN PENTING
/// =============================================================================
///
/// 1. Untuk BB/U: Z-score -2 adalah batas bawah berat badan normal
///    - Z ≤ -3: Berat Badan Sangat Kurang (Severely Underweight)
///    - Z > -3 && Z < -2: Berat Badan Kurang (Underweight)
///    - Z ≥ -2 && Z ≤ 1: Berat Badan Normal
///    - Z > 1: Risiko Berat Badan Lebih
///
/// 2. Untuk PB/U: Z-score -2 adalah batas bawah tinggi normal
///    - Z < -3: Sangat Pendek (Severely Stunted)
///    - Z ≥ -3 && Z < -2: Pendek (Stunted)
///    - Z ≥ -2 && Z ≤ 3: Normal
///    - Z > 3: Tinggi
///
/// 3. Untuk BB/PB: Z-score -2 dan +1 adalah batas normal
///    - Z < -3: Gizi Buruk (Severely Wasted)
///    - Z ≥ -3 && Z < -2: Gizi Kurang (Wasted)
///    - Z ≥ -2 && Z ≤ 1: Gizi Baik
///    - Z > 1 && Z ≤ 2: Berisiko Gizi Lebih
///    - Z > 2 && Z ≤ 3: Gizi Lebih
///    - Z > 3: Obesitas
///
/// =============================================================================

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Helper class untuk mendapatkan label dan warna status gizi
class StatusHelper {
  StatusHelper._();

  // ==========================================================================
  // STATUS GIZI (BB/PB atau BB/TB)
  // ==========================================================================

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

  // ==========================================================================
  // STATUS BERAT BADAN (BB/U)
  // ==========================================================================

  /// Mendapatkan label untuk status BB/U
  /// Aturan:
  /// - Z < -3: Berat Badan Sangat Kurang
  /// - Z >= -3 && Z < -2: Berat Badan Kurang
  /// - Z >= -2 && Z <= 1: Berat Badan Normal
  /// - Z > 1: Risiko Berat Badan Lebih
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

  // ==========================================================================
  // STATUS TINGGI BADAN (PB/U atau TB/U)
  // ==========================================================================

  /// Mendapatkan label untuk status PB/U atau TB/U
  /// Aturan:
  /// - Z < -3: Sangat Pendek
  /// - Z >= -3 && Z < -2: Pendek (Stunted)
  /// - Z >= -2 && Z <= 3: Normal
  /// - Z > 3: Tinggi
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

  // ==========================================================================
  // KPSP INTERPRETATION
  // ==========================================================================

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