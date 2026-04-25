/// Data rekomendasi gizi dan stimulasi berdasarkan Buku KIA Kemenkes
/// Semua data adalah STATIC — tidak perlu fetch dari server
library;

// ─── Data Models ──────────────────────────────────────────────

/// Hasil generate rekomendasi gabungan gizi + stimulasi
class RecommendationResult {
  const RecommendationResult({
    required this.ageMonths,
    required this.nutritionTips,
    required this.stimulationTips,
    required this.summary,
    required this.urgencyLevel, // 'normal' | 'warning' | 'danger'
  });

  final int ageMonths;
  final List<String> nutritionTips;
  final List<String> stimulationTips;
  final String summary;
  final String urgencyLevel;

  Map<String, dynamic> toMap() => {
    'age_months': ageMonths,
    'nutrition_tips': nutritionTips,
    'stimulation_tips': stimulationTips,
    'summary': summary,
    'urgency_level': urgencyLevel,
  };

  factory RecommendationResult.fromMap(Map<String, dynamic> map) {
    return RecommendationResult(
      ageMonths: (map['age_months'] as num?)?.toInt() ?? 0,
      nutritionTips: (map['nutrition_tips'] as List?)?.cast<String>() ?? [],
      stimulationTips: (map['stimulation_tips'] as List?)?.cast<String>() ?? [],
      summary: map['summary'] as String? ?? '',
      urgencyLevel: map['urgency_level'] as String? ?? 'normal',
    );
  }
}

// ─── Rekomendasi Gizi ─────────────────────────────────────────

/// Rekomendasi gizi per usia (bulan) dan status gizi
/// Keys nutritional status: 'good' | 'under' | 'severe' | 'over' | 'obese'
class NutritionRecommendationData {
  static const Map<int, Map<String, List<String>>> _data = {
    6: {
      'good': [
        'Lanjutkan ASI eksklusif atau lanjutkan pemberian ASI.',
        'Mulai MPASI bertahap: bubur halus, pure buah, sayuran lunak.',
        'Berikan makanan 2-3 kali sehari dengan porsi 2-3 sendok makan.',
        'Pastikan tekstur makanan halus dan mudah ditelan.',
        'Hindari garam, gula, dan bumbu penyedap pada makanan bayi.',
      ],
      'under': [
        'Tingkatkan frekuensi menyusui dan pastikan ASI cukup.',
        'Mulai MPASI lebih beragam: protein hewani (hati ayam, telur, ikan).',
        'Berikan makanan bergizi tinggi kalori seperti alpukat, pisang, kentang.',
        'Konsultasikan ke tenaga kesehatan untuk pemantauan berat badan.',
        'Pertimbangkan suplementasi vitamin dan mineral sesuai anjuran dokter.',
      ],
      'severe': [
        '⚠️ SEGERA bawa anak ke Puskesmas atau RS terdekat!',
        'Anak membutuhkan penanganan gizi buruk oleh tenaga kesehatan.',
        'Jangan tunda — gizi buruk dapat memengaruhi pertumbuhan otak.',
        'Lanjutkan pemberian ASI sambil menunggu penanganan medis.',
      ],
      'over': [
        'Evaluasi porsi MPASI — pastikan tidak berlebihan.',
        'Hindari makanan tinggi kalori kosong (biskuit, jus buah kemasan).',
        'Perbanyak sayuran dan buah segar.',
        'Pertahankan ASI sebagai minuman utama.',
        'Konsultasikan ke dokter anak untuk evaluasi lebih lanjut.',
      ],
      'obese': [
        '⚠️ Konsultasikan ke dokter anak segera untuk penanganan obesitas.',
        'Hentikan pemberian susu formula berlebih.',
        'Evaluasi total asupan kalori bersama ahli gizi.',
        'Lanjutkan ASI dan MPASI seimbang sesuai anjuran dokter.',
      ],
    },
    9: {
      'good': [
        'Berikan makanan 3 kali sehari + 1-2 kali selingan.',
        'Porsi: 3-4 sendok makan per kali makan, tingkatkan bertahap.',
        'Variasikan: nasi tim, sayuran, ikan, ayam, tempe, tahu.',
        'Berikan finger food: potongan buah lunak, biskuit bayi.',
        'Lanjutkan ASI atau susu formula sesuai kebutuhan.',
      ],
      'under': [
        'Tingkatkan frekuensi makan menjadi 4-5 kali/hari.',
        'Tambahkan sumber protein setiap kali makan (telur, ikan, ayam, tempe).',
        'Fortifikasi makanan dengan minyak kelapa atau margarin untuk kalori ekstra.',
        'Pantau berat badan setiap 2 minggu.',
        'Rujuk ke ahli gizi jika berat badan tidak meningkat dalam 2 minggu.',
      ],
      'severe': [
        '⚠️ SEGERA ke Puskesmas — anak butuh penanganan gizi buruk.',
        'Kemungkinan perlu rawat inap dan terapi nutrisi.',
        'Jangan berikan makanan sembarangan sebelum berkonsultasi.',
      ],
      'over': [
        'Kurangi porsi karbohidrat sederhana (nasi, bubur, roti putih).',
        'Perbanyak sayuran hijau dan buah segar.',
        'Hindari minuman manis dan makanan kemasan.',
        'Batasi camilan tinggi kalori.',
      ],
      'obese': [
        '⚠️ Konsultasikan ke dokter anak untuk penanganan obesitas.',
        'Evaluasi pola makan bersama ahli gizi.',
        'Hindari makanan tinggi lemak dan gula.',
      ],
    },
    12: {
      'good': [
        'Berikan makanan keluarga yang sudah disesuaikan teksturnya.',
        'Porsi: 100-150 ml (4-5 sendok makan) per kali makan.',
        'Makan bersama keluarga untuk stimulasi sosial.',
        'Variasikan lauk: ikan, telur, ayam, daging, tempe, tahu.',
        'Berikan susu 350-500 ml/hari (ASI atau susu formula).',
      ],
      'under': [
        'Tingkatkan densitas kalori makanan: tambah minyak, santan, atau margarin.',
        'Pastikan anak mendapat protein hewani minimal 1x/hari.',
        'Beri makan anak dalam suasana menyenangkan, tanpa paksaan.',
        'Pantau BB setiap bulan dan catat di KMS.',
        'Konsultasi ke posyandu atau Puskesmas.',
      ],
      'severe': [
        '⚠️ SEGERA ke fasilitas kesehatan — gizi buruk butuh penanganan segera.',
        'Anak mungkin perlu terapi F-75/F-100 (formula terapeutik).',
        'Jangan tunda penanganan medis.',
      ],
      'over': [
        'Evaluasi pola makan keseluruhan keluarga.',
        'Batasi makanan tinggi gula dan lemak jenuh.',
        'Dorong aktivitas fisik aktif dan bermain.',
        'Kurangi waktu duduk pasif (tidak ada screen time usia <2 tahun).',
      ],
      'obese': [
        '⚠️ Rujuk ke dokter anak dan ahli gizi untuk program penanganan obesitas.',
        'Modifikasi gaya hidup keluarga secara keseluruhan.',
        'Pantau BB dan IMT secara berkala.',
      ],
    },
    15: {
      'good': [
        'Porsi makan: 125 ml (¾ mangkuk kecil) per kali makan.',
        'Makan 3x utama + 2x selingan bergizi.',
        'Kenalkan berbagai tekstur dan rasa untuk menghindari picky eater.',
        'Ajak anak makan bersama dan ciptakan suasana menyenangkan.',
        'Batasi gula dan garam dalam masakan.',
      ],
      'under': [
        'Beri makan lebih sering dengan porsi kecil (5-6 kali/hari).',
        'Perkaya makanan dengan bahan bergizi tinggi: kuning telur, hati, ikan.',
        'Hindari memberikan minuman (susu/jus) sebelum makan utama.',
        'Pantau di posyandu setiap bulan.',
      ],
      'severe': [
        '⚠️ SEGERA ke Puskesmas untuk program Pemberian Makanan Tambahan (PMT).',
        'Ikuti program tatalaksana gizi buruk setempat.',
      ],
      'over': [
        'Porsi sayur lebih banyak dari karbohidrat.',
        'Hindari makanan kemasan, keripik, dan minuman manis.',
        'Tingkatkan aktivitas fisik — bermain aktif minimal 30 menit/hari.',
      ],
      'obese': [
        '⚠️ Konsultasikan ke dokter anak — obesitas di usia ini butuh penanganan khusus.',
        'Program diet anak harus dibimbing ahli gizi.',
      ],
    },
    18: {
      'good': [
        'Porsi makan: 150 ml (1 mangkuk kecil) per kali makan.',
        'Sajikan makanan berwarna-warni untuk nutrisi seimbang.',
        'Batasi susu formula — utamakan makanan padat bergizi.',
        'Libatkan anak dalam memilih makanan (dalam pilihan sehat).',
        'Hindari membiasakan makan sambil menonton.',
      ],
      'under': [
        'Evaluasi total asupan kalori harian — konsultasikan ke ahli gizi.',
        'Berikan PMT-Pemulihan jika tersedia di posyandu.',
        'Pastikan anak mendapat makanan sumber besi (daging merah, hati, bayam).',
        'Cek apakah ada penyakit penyerta yang memengaruhi nafsu makan.',
      ],
      'severe': [
        '⚠️ Segera bawa ke fasilitas kesehatan — gizi buruk stadium ini berbahaya.',
        'Anak mungkin perlu dirawat di rumah sakit.',
      ],
      'over': [
        'Batasi snack dan makanan manis.',
        'Dorong aktivitas fisik aktif setiap hari.',
        'Sajikan buah sebagai pilihan camilan utama.',
      ],
      'obese': [
        '⚠️ Rujuk ke dokter anak untuk evaluasi menyeluruh.',
        'Program manajemen berat badan harus melibatkan keluarga.',
      ],
    },
    21: {
      'good': [
        'Porsi makan: ¾-1 piring kecil dewasa per kali makan.',
        'Makan 3x utama + 2x selingan sehat.',
        'Biasakan makan di meja makan, tidak sambil bermain.',
        'Kenalkan aneka jenis sayuran sejak dini.',
        'Batasi konsumsi gula tambahan < 5 gram/hari.',
      ],
      'under': [
        'Evaluasi penyebab BB kurang: nafsu makan, sakit, atau pola asuh.',
        'Berikan makanan padat kalori sehat: alpukat, telur, kacang-kacangan.',
        'Konsultasikan ke dokter atau ahli gizi.',
      ],
      'severe': [
        '⚠️ SEGERA ke Puskesmas atau RS — gizi buruk perlu penanganan intensif.',
      ],
      'over': [
        'Evaluasi jenis dan porsi makanan harian.',
        'Perbanyak waktu bermain aktif di luar ruangan.',
        'Hindari reward makanan (jangan gunakan makanan sebagai hadiah).',
      ],
      'obese': [
        '⚠️ Konsultasikan ke dokter anak dan ahli gizi untuk rencana penanganan.',
        'Libatkan seluruh keluarga dalam perubahan gaya hidup.',
      ],
    },
    24: {
      'good': [
        'Porsi makan: 1 piring kecil per kali makan (nasi + lauk + sayur).',
        'Perkenalkan makanan keluarga dengan bumbu ringan.',
        'Tawarkan air putih sebagai minuman utama.',
        'Beri camilan sehat: buah, ubi rebus, kacang-kacangan.',
        'Hindari makanan tinggi garam dan MSG.',
      ],
      'under': [
        'Cari tahu penyebab: anak susah makan, sakit berulang, atau asupan kurang.',
        'Tingkatkan variasi dan daya tarik visual makanan.',
        'Berikan Vitamin A sesuai jadwal posyandu.',
        'Diskusikan dengan dokter anak atau ahli gizi.',
      ],
      'severe': [
        '⚠️ SEGERA ke Puskesmas — anak membutuhkan program gizi intensif.',
        'Daftarkan ke program PMT-Pemulihan setempat.',
      ],
      'over': [
        'Evaluasi pola makan seluruh keluarga.',
        'Tingkatkan aktivitas fisik dan waktu bermain di luar.',
        'Batasi screen time maksimal 1 jam/hari.',
        'Hindari makanan cepat saji.',
      ],
      'obese': [
        '⚠️ Rujuk ke dokter anak — obesitas pada anak 2 tahun meningkatkan risiko jangka panjang.',
        'Program manajemen berat badan harus dibimbing tenaga kesehatan.',
      ],
    },
  };

  /// Ambil tips gizi berdasarkan usia dan status gizi
  /// [nutritionalStatus]: 'good' | 'under' | 'severe' | 'over' | 'obese'
  static List<String> getByAge(int ageMonths, String nutritionalStatus) {
    // Cari kelompok usia terdekat
    final ageGroup = _getNearestAgeGroup(ageMonths);
    final ageData = _data[ageGroup] ?? _data[6]!;
    return ageData[nutritionalStatus] ?? ageData['good']!;
  }

  static int _getNearestAgeGroup(int ageMonths) {
    const groups = [6, 9, 12, 15, 18, 21, 24];
    int best = groups.first;
    for (final g in groups) {
      if (g <= ageMonths) best = g;
    }
    return best;
  }

  static String getUrgencyLevel(String nutritionalStatus) {
    return switch (nutritionalStatus) {
      'severe' || 'obese' => 'danger',
      'under' || 'over' => 'warning',
      _ => 'normal',
    };
  }
}

// ─── Rekomendasi Stimulasi ─────────────────────────────────────

/// Rekomendasi stimulasi berdasarkan interpretasi KPSP
class StimulationRecommendationData {
  static const Map<String, Map<int, List<String>>> _data = {
    'appropriate': {
      6: [
        'Ajak bayi berbicara dan bernyanyi setiap hari.',
        'Tunjukkan benda berwarna cerah dan biarkan bayi meraihnya.',
        'Berikan mainan berbunyi yang aman untuk digenggam.',
        'Lakukan skin-to-skin contact dan kontak mata sesering mungkin.',
        'Bacakan buku gambar cerah meski bayi belum mengerti.',
      ],
      9: [
        'Ajak bayi bermain ciluk-ba untuk stimulasi kognitif.',
        'Berikan kubus atau mangkuk plastik aman untuk eksplorasi.',
        'Latih duduk dengan bantal penyangga dan bantu berdiri.',
        'Perbanyak interaksi verbal — respons setiap suara yang dibuat bayi.',
        'Sediakan cermin aman untuk bayi mengamati dirinya.',
      ],
      12: [
        'Dorong anak berjalan dengan memegang tangan atau furniture.',
        'Bacakan buku cerita bergambar setiap malam.',
        'Ajak bermain tiru-tiruan: tepuk tangan, dadah.',
        'Kenalkan nama-nama benda di sekitar rumah.',
        'Berikan mainan susun (stacking toys) untuk motorik halus.',
      ],
      15: [
        'Dorong dan puji setiap usaha anak berjalan sendiri.',
        'Ajak bermain pura-pura: masak-masakan, telepon-teleponan.',
        'Bacakan buku dan minta anak menunjuk gambar.',
        'Berikan krayon besar dan kertas untuk coret-coret.',
        'Ajak bermain di luar ruangan untuk stimulasi sensorik.',
      ],
      18: [
        'Ajak bermain sorting (memilah bentuk/warna).',
        'Baca buku dan tanyakan: "Ini apa?" untuk perkembangan bahasa.',
        'Berikan balok kayu untuk menyusun menara.',
        'Ajak bermain peran sederhana.',
        'Nyanyikan lagu anak-anak sambil menggerakkan tangan.',
      ],
      21: [
        'Ajak anak membantu pekerjaan sederhana: merapikan mainan.',
        'Dorong anak berbicara dalam kalimat pendek.',
        'Berikan puzzle 2-4 keping untuk problem solving.',
        'Bacakan cerita interaktif dan minta anak menyelesaikan kalimat.',
        'Sediakan playdough untuk stimulasi motorik halus.',
      ],
      24: [
        'Ajak bermain pura-pura yang lebih kompleks.',
        'Dukung sosialisasi dengan anak sebaya (playdate, PAUD).',
        'Bacakan buku dengan alur cerita sederhana.',
        'Berikan puzzle 4-6 keping.',
        'Ajak anak bernyanyi dan menari bersama.',
      ],
    },
    'doubtful': {
      6: [
        '⚠️ Perkembangan meragukan — tingkatkan frekuensi stimulasi.',
        'Lakukan latihan tengkurap minimal 3x15 menit/hari.',
        'Latih bayi mengikuti gerak benda dengan mata semakin sering.',
        'Perbanyak interaksi vokal: respons setiap celoteh bayi.',
        'Bawa ke Puskesmas untuk kontrol dalam 2 minggu.',
      ],
      9: [
        '⚠️ Tingkatkan stimulasi — fokus pada perkembangan terlambat.',
        'Latih memindahkan mainan dari tangan ke tangan.',
        'Latih duduk mandiri setiap hari dengan pengawasan.',
        'Perbanyak bermain interaktif dan kontak mata.',
        'Konsultasikan ke dokter anak atau bidan dalam 2 minggu.',
      ],
      12: [
        '⚠️ Perkembangan meragukan — perlu stimulasi lebih intensif.',
        'Dorong anak berdiri dan melangkah secara aktif setiap hari.',
        'Latih memanggil mama/papa dan tiru kata-kata.',
        'Sediakan lebih banyak waktu bermain bersama.',
        'Periksakan ke bidan atau dokter anak dalam 2 minggu.',
      ],
      15: [
        '⚠️ Tingkatkan stimulasi di area perkembangan yang terlambat.',
        'Latih berjalan dengan dukungan lebih intensif.',
        'Dorong komunikasi dengan kata-kata sederhana setiap saat.',
        'Catat perkembangan dan sampaikan ke tenaga kesehatan.',
        'Kembali ke Puskesmas dalam 2 minggu untuk kontrol.',
      ],
      18: [
        '⚠️ Hasil KPSP meragukan — perkembangan perlu diperhatikan.',
        'Latih motorik kasar: jalan, lari segitiga, naik-turun tangga rendah.',
        'Perbanyak kegiatan berbicara dan membaca buku bergambar.',
        'Ajak bermain interaktif setiap hari minimal 30 menit.',
        'Konsultasikan ke dokter anak atau bidan dalam 2 minggu.',
      ],
      21: [
        '⚠️ Stimulasi lebih sering di semua aspek perkembangan.',
        'Latih anak mengucapkan kata-kata baru setiap hari.',
        'Dorong kemandirian: pakai kaos kaki, makan sendiri.',
        'Catat kemajuan dan bawa kontrol ke Puskesmas 2 minggu lagi.',
      ],
      24: [
        '⚠️ Perkembangan meragukan di usia 2 tahun — perlu evaluasi mendalam.',
        'Tingkatkan stimulasi bahasa: sering diajak berbicara dan membaca.',
        'Dorong keterlibatan dalam aktivitas bersama teman sebaya.',
        'Segera konsultasikan ke dokter anak dalam 2 minggu.',
      ],
    },
    'deviation': {
      6: [
        '❗ KEMUNGKINAN PENYIMPANGAN PERKEMBANGAN.',
        'Bawa segera ke Puskesmas atau dokter anak untuk evaluasi menyeluruh.',
        'Jangan tunda — penanganan dini sangat menentukan hasil.',
        'Tetap berikan stimulasi sebanyak mungkin sambil menunggu jadwal konsultasi.',
      ],
      9: [
        '❗ PERLU EVALUASI SEGERA — kemungkinan keterlambatan perkembangan.',
        'Bawa ke dokter anak atau Puskesmas untuk pemeriksaan menyeluruh.',
        'Minta rujukan ke ahli tumbuh kembang anak (dokter spesialis anak).',
        'Catat semua yang bisa dan tidak bisa dilakukan anak untuk dilaporkan ke dokter.',
      ],
      12: [
        '❗ KEMUNGKINAN PENYIMPANGAN — evaluasi medis diperlukan segera.',
        'Bawa ke dokter anak untuk anamnesis dan pemeriksaan neurologis.',
        'Minta rujukan ke ahli tumbuh kembang anak.',
        'Jangan biarkan berlalu tanpa penanganan profesional.',
      ],
      15: [
        '❗ Hasil KPSP mengindikasikan kemungkinan penyimpangan.',
        'Segera ke dokter anak atau rumah sakit untuk evaluasi komprehensif.',
        'Terapi tumbuh kembang (fisioterapi/terapi wicara) mungkin dibutuhkan.',
      ],
      18: [
        '❗ PENYIMPANGAN PERKEMBANGAN — butuh penanganan segera.',
        'Bawa ke spesialis anak atau klinik tumbuh kembang.',
        'Pertimbangkan program intervensi dini (early intervention).',
        'Dukungan keluarga sangat penting dalam proses ini.',
      ],
      21: [
        '❗ Kemungkinan penyimpangan perkembangan — jangan tunda evaluasi.',
        'Kunjungi dokter anak atau klinik tumbuh kembang segera.',
        'Diskusikan opsi terapi tumbuh kembang yang sesuai.',
      ],
      24: [
        '❗ Hasil KPSP menunjukkan kemungkinan penyimpangan bermakna.',
        'Evaluasi oleh dokter spesialis anak mutlak diperlukan.',
        'Program intervensi dini sangat dianjurkan — semakin cepat semakin baik.',
        'Usia 2 tahun adalah waktu kritis untuk penanganan keterlambatan perkembangan.',
      ],
    },
  };

  /// Ambil tips stimulasi berdasarkan usia dan interpretasi KPSP
  static List<String> getByAgeAndInterpretation(
    int ageMonths,
    String interpretationCode,
  ) {
    const groups = [6, 9, 12, 15, 18, 21, 24];
    int ageGroup = groups.first;
    for (final g in groups) {
      if (g <= ageMonths) ageGroup = g;
    }

    final interpData = _data[interpretationCode] ?? _data['appropriate']!;
    return interpData[ageGroup] ?? interpData[groups.last]!;
  }
}
