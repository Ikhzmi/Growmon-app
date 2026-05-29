import 'package:flutter/material.dart';

class Tip {
  final String tag, title, body;
  final Color tagColor, tagBg;
  final IconData icon;
  const Tip({
    required this.tag,
    required this.tagColor,
    required this.tagBg,
    required this.title,
    required this.body,
    required this.icon,
  });
}

class TipsHariIniCard extends StatefulWidget {
  const TipsHariIniCard({super.key});

  @override
  State<TipsHariIniCard> createState() => _TipsHariIniCardState();
}

class _TipsHariIniCardState extends State<TipsHariIniCard> {
  late int _dayIndex;
  late int _idx;

  static const _tips = [
    // Hari 1 (Senin / Day 1)
    Tip(
      tag: 'Gizi',
      tagColor: Color(0xFF00897B),
      tagBg: Color(0xFFE0F2F1),
      title: 'Protein Hewani Cegah Stunting',
      body:
          'Berikan telur, ikan, atau daging mulai usia 6 bulan. Protein hewani penting untuk pembentukan sel otak dan tubuh si kecil.',
      icon: Icons.egg_alt_rounded,
    ),
    Tip(
      tag: 'Stimulasi',
      tagColor: Color(0xFFE65100),
      tagBg: Color(0xFFFFF3E0),
      title: 'Latih Motorik dengan Tummy Time',
      body:
          'Lakukan tummy time (tengkurap) 2-3 kali sehari selama beberapa menit untuk memperkuat otot leher, bahu, dan punggung bayi.',
      icon: Icons.child_care_rounded,
    ),
    Tip(
      tag: 'Imunisasi',
      tagColor: Color(0xFF7B1FA2),
      tagBg: Color(0xFFF3E5F5),
      title: 'Imunisasi Rutin Lengkap',
      body:
          'Jadwal imunisasi tepat waktu melindungi si kecil dari penyakit infeksi berbahaya. Jangan tunda kunjungan ke Posyandu/Puskesmas.',
      icon: Icons.vaccines_rounded,
    ),

    // Hari 2 (Selasa / Day 2)
    Tip(
      tag: 'Pola Tidur',
      tagColor: Color(0xFF1565C0),
      tagBg: Color(0xFFE3F2FD),
      title: 'Tidur Cukup untuk Tumbuh Kembang',
      body:
          'Hormon pertumbuhan dilepaskan maksimal saat tidur nyenyak. Jaga rutinitas tidur malam yang tenang dan teratur.',
      icon: Icons.bedtime_rounded,
    ),
    Tip(
      tag: 'Perkembangan',
      tagColor: Color(0xFFE91E8C),
      tagBg: Color(0xFFFCE4EC),
      title: 'Ajak Bicara & Bermain Bersama',
      body:
          'Senyuman, tatapan mata, dan ajakan bicara merangsang pertumbuhan saraf otak (sinapsis) yang mendukung kemampuan komunikasi anak.',
      icon: Icons.record_voice_over_rounded,
    ),
    Tip(
      tag: 'Kebersihan',
      tagColor: Color(0xFF2E7D32),
      tagBg: Color(0xFFE8F5E9),
      title: 'Cuci Tangan Sebelum Menyuapi',
      body:
          'Kebersihan tangan mencegah kuman masuk ke tubuh bayi yang belum memiliki kekebalan sempurna. Gunakan sabun dan air mengalir.',
      icon: Icons.clean_hands_rounded,
    ),

    // Hari 3 (Rabu / Day 3)
    Tip(
      tag: 'Kasih Sayang',
      tagColor: Color(0xFFD84315),
      tagBg: Color(0xFFFBE9E7),
      title: 'Pelukan & Kontak Fisik (Bonding)',
      body:
          'Sentuhan lembut dan pelukan hangat memberikan rasa aman pada bayi, mendukung perkembangan emosi yang stabil dan percaya diri.',
      icon: Icons.favorite_rounded,
    ),
    Tip(
      tag: 'Gizi',
      tagColor: Color(0xFF00897B),
      tagBg: Color(0xFFE0F2F1),
      title: 'Pentingnya ASI Eksklusif',
      body:
          'Berikan ASI eksklusif hingga bayi berusia 6 bulan tanpa makanan pendamping lain guna membentuk antibodi tubuh yang kuat.',
      icon: Icons.water_drop_rounded,
    ),
    Tip(
      tag: 'Stimulasi',
      tagColor: Color(0xFFE65100),
      tagBg: Color(0xFFFFF3E0),
      title: 'Membaca Buku Sejak Dini',
      body:
          'Membaca buku bergambar bersama bayi dapat meningkatkan kosa kata dan melatih fokus serta memori verbalnya.',
      icon: Icons.menu_book_rounded,
    ),

    // Hari 4 (Kamis / Day 4)
    Tip(
      tag: 'Keamanan',
      tagColor: Color(0xFFC62828),
      tagBg: Color(0xFFFFEBEE),
      title: 'Amankan Area Bermain Anak',
      body:
          'Pastikan sudut meja tumpul, colokan listrik tertutup, dan jauhkan benda kecil berbahaya dari jangkauan si kecil.',
      icon: Icons.security_rounded,
    ),
    Tip(
      tag: 'Gizi',
      tagColor: Color(0xFF00897B),
      tagBg: Color(0xFFE0F2F1),
      title: 'Kenalkan Sayur dan Buah Asli',
      body:
          'Biasakan si kecil mengonsumsi sayur dan buah murni tanpa tambahan gula/garam berlebih agar terhindar dari obesitas dini.',
      icon: Icons.apple_rounded,
    ),
    Tip(
      tag: 'Kesehatan',
      tagColor: Color(0xFF2E7D32),
      tagBg: Color(0xFFE8F5E9),
      title: 'Jaga Hidrasi Si Kecil',
      body:
          'Pastikan anak minum cukup air putih (atau ASI/SF jika di bawah 1 tahun) agar organ tubuhnya berfungsi optimal.',
      icon: Icons.local_drink_rounded,
    ),

    // Hari 5 (Jumat / Day 5)
    Tip(
      tag: 'Stimulasi',
      tagColor: Color(0xFFE65100),
      tagBg: Color(0xFFFFF3E0),
      title: 'Bermain Cilukba (Peek-a-boo)',
      body:
          'Bermain cilukba membantu anak memahami konsep ketetapan objek (object permanence) bahwa benda ada walau tak terlihat.',
      icon: Icons.visibility_rounded,
    ),
    Tip(
      tag: 'Pola Tidur',
      tagColor: Color(0xFF1565C0),
      tagBg: Color(0xFFE3F2FD),
      title: 'Kurangi Screen Time Sebelum Tidur',
      body:
          'Hindari gadget 1-2 jam sebelum tidur karena cahaya biru layar dapat menghambat produksi hormon melatonin (hormon tidur).',
      icon: Icons.phonelink_off_rounded,
    ),
    Tip(
      tag: 'Kebersihan',
      tagColor: Color(0xFF2E7D32),
      tagBg: Color(0xFFE8F5E9),
      title: 'Rawat Kesehatan Gigi Susu',
      body:
          'Bersihkan gusi bayi dengan kasa steril lembap. Gosok gigi susu pertamanya secara lembut dengan sikat gigi khusus bayi.',
      icon: Icons.brush_rounded,
    ),

    // Hari 6 (Sabtu / Day 6)
    Tip(
      tag: 'Perkembangan',
      tagColor: Color(0xFFE91E8C),
      tagBg: Color(0xFFFCE4EC),
      title: 'Hargai Proses Belajar Anak',
      body:
          'Berikan pujian yang spesifik saat anak mencoba hal baru, seperti belajar berdiri atau membereskan mainannya sendiri.',
      icon: Icons.thumb_up_rounded,
    ),
    Tip(
      tag: 'Gizi',
      tagColor: Color(0xFF00897B),
      tagBg: Color(0xFFE0F2F1),
      title: 'Batasi Makanan Olahan',
      body:
          'Hindari sosis, nugget instan, atau camilan berpengawet. Sajikan makanan segar yang diolah sendiri di rumah.',
      icon: Icons.no_food_rounded,
    ),
    Tip(
      tag: 'Stimulasi',
      tagColor: Color(0xFFE65100),
      tagBg: Color(0xFFFFF3E0),
      title: 'Bermain Sensorik (Sensory Play)',
      body:
          'Biarkan anak menyentuh berbagai tekstur seperti pasir, beras, atau air untuk melatih kepekaan indra peraba sarafnya.',
      icon: Icons.touch_app_rounded,
    ),

    // Hari 7 (Minggu / Day 7)
    Tip(
      tag: 'Kesehatan',
      tagColor: Color(0xFF2E7D32),
      tagBg: Color(0xFFE8F5E9),
      title: 'Pantau Grafik Tumbuh Kembang',
      body:
          'Lakukan pengukuran berat dan panjang badan secara berkala setiap bulan untuk memantau tren pertumbuhan di kurva KMS.',
      icon: Icons.stacked_line_chart_rounded,
    ),
    Tip(
      tag: 'Kasih Sayang',
      tagColor: Color(0xFFD84315),
      tagBg: Color(0xFFFBE9E7),
      title: 'Dengarkan Keluh Kesah Si Kecil',
      body:
          'Gunakan metode active listening saat anak berbicara untuk melatih kecerdasan emosional dan kedekatan dengannya.',
      icon: Icons.hearing_rounded,
    ),
    Tip(
      tag: 'Stimulasi',
      tagColor: Color(0xFFE65100),
      tagBg: Color(0xFFFFF3E0),
      title: 'Kenalkan Bunyi Alat Musik',
      body:
          'Mendengarkan musik atau memainkan mainan berbunyi membantu mengasah pendengaran dan koordinasi motorik anak.',
      icon: Icons.music_note_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _dayIndex = (DateTime.now().weekday - 1) % 7;
    _idx = 0;
  }

  @override
  Widget build(BuildContext context) {
    final todayTips = [
      _tips[_dayIndex * 3],
      _tips[_dayIndex * 3 + 1],
      _tips[_dayIndex * 3 + 2],
    ];
    final tip = todayTips[_idx];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF1A0A12),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'TIPS HARI INI',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF5C3A4A),
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => _idx = (_idx + 1) % 3),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A0A12),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF880E4F).withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: -10,
                  child: Icon(
                    tip.icon,
                    size: 90,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tip.tagBg,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            tip.tag.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: tip.tagColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Tips ${_idx + 1}/3',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.4),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.touch_app_rounded,
                          size: 12,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tip.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.25,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tip.body,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.65),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ...List.generate(
                          3,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: i == _idx ? 20 : 5,
                            height: 5,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color:
                                  i == _idx
                                      ? const Color(0xFFE91E8C)
                                      : Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Ketuk untuk tip berikutnya',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
