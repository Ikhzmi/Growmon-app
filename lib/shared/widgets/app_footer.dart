import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF5F7),
        border: Border(top: BorderSide(color: Color(0xFFFFD6E0), width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo Kemenkes (Kiri)
          const _LogoBadge(
            assetPath: 'assets/images/logokemkes.png',
            height: 28,
          ),

          const SizedBox(width: 8),

          // Info Text (Tengah) - 3 baris center aligned
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: const [
                // Baris 1: Ketua
                Text(
                  'Ketua: Sukaisi, S.SiT, M.Biomed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    color: Color(0xFF616161),
                    height: 1.3,
                  ),
                ),

                // Baris 2: Anggota
                Text(
                  'Anggota: Zuraidah, S.SiT, M.Kes & Alfrianne, SST, MKM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    color: Color(0xFF616161),
                    height: 1.3,
                  ),
                ),

                // Baris 3: Penelitian Hibah
                Text(
                  'Penelitian Hibah Kementerian Kesehatan RI © 2026',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8,
                    color: Color(0xFF9E9E9E),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Logo Polkes (Kanan)
          const _LogoBadge(assetPath: 'assets/images/polkes.png', height: 60),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Logo badge — load dari asset, fallback ke ikon jika gagal
// ─────────────────────────────────────────────────────────────────────────────
class _LogoBadge extends StatelessWidget {
  final String assetPath;
  final double height;

  const _LogoBadge({required this.assetPath, this.height = 36});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: height,
      fit: BoxFit.contain,
      errorBuilder:
          (_, __, ___) => Container(
            height: height,
            width: height,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EB),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.local_hospital_outlined,
              size: 16,
              color: Color(0xFFAD2B57),
            ),
          ),
    );
  }
}
