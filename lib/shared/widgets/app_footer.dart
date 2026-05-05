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
        border: Border(
          top: BorderSide(color: Color(0xFFFFD6E0), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo Kemenkes (Kiri)
          const _LogoBadge(
            assetPath: 'assets/images/logokemkes.png',
            height: 32,
          ),
          
          const SizedBox(width: 8),
          
          // Info Text (Tengah)
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ketua & Anggota
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: const [
                    _CompactInfo(
                      label: 'KETUA PENELITI',
                      text: 'Sukaisi, S.SiT, M.Biomed',
                    ),
                    _Dot(),
                    _CompactInfo(
                      label: 'ANGGOTA',
                      text: 'Zuraidah, S.SiT, M.Kes\nAlfrianne, SST, MKM',
                    ),
                  ],
                ),
                
                const SizedBox(height: 6),
                
                // Penelitian Hibah (Paling Bawah)
                const Text(
                  'Penelitian Hibah Kementerian Kesehatan RI © 2026',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 8,
                    color: Color(0xFF9E9E9E),
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Logo Polkes (Kanan)
          const _LogoBadge(
            assetPath: 'assets/images/polkes.png',
            height: 32,
          ),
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
      errorBuilder: (_, __, ___) => Container(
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

// ─────────────────────────────────────────────────────────────────────────────
// Compact Info block — label + text
// ─────────────────────────────────────────────────────────────────────────────
class _CompactInfo extends StatelessWidget {
  final String label;
  final String text;

  const _CompactInfo({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 7,
            fontWeight: FontWeight.w800,
            color: Color(0xFFAD2B57),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 8,
            color: Color(0xFF616161),
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Titik pemisah antar info block
// ─────────────────────────────────────────────────────────────────────────────
class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: 3,
      margin: const EdgeInsets.only(top: 6),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFFFD6E0),
      ),
    );
  }
}
