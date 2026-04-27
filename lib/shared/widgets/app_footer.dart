import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF5F7),
        border: Border(
          top: BorderSide(color: Color(0xFFFFD6E0), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Logo row ────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Kemenkes
              _LogoBadge(
                assetPath: 'assets/images/logokemkes.png',
                height: 36,
              ),
              const SizedBox(width: 12),
              // Divider
              Container(width: 1, height: 32, color: const Color(0xFFFFD6E0)),
              const SizedBox(width: 12),
              // Logo Polkes
              _LogoBadge(
                assetPath: 'assets/images/polkes.png',
                height: 36,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // ── Info row ─────────────────────────────────────────────────────
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: const [
              _InfoBlock(
                label: 'KETUA PENELITI',
                lines: ['Sukaisi, S.SiT, M.Biomed'],
              ),
              _Dot(),
              _InfoBlock(
                label: 'ANGGOTA',
                lines: ['Zuraidah, S.SiT, M.Kes', 'Alfrianne, SST, MKM'],
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ── Copyright ────────────────────────────────────────────────────
          Text(
            'Penelitian Hibah Kementerian Kesehatan RI © 2026',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFFBDBDBD),
              letterSpacing: 0.3,
            ),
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
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.local_hospital_outlined,
          size: 20,
          color: Color(0xFFAD2B57),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info block — label + satu atau beberapa baris
// ─────────────────────────────────────────────────────────────────────────────
class _InfoBlock extends StatelessWidget {
  final String label;
  final List<String> lines;

  const _InfoBlock({required this.label, required this.lines});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Color(0xFFAD2B57),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        ...lines.map(
          (line) => Text(
            line,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF424242),
              height: 1.5,
            ),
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
      width: 4,
      height: 4,
      margin: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFFFD6E0),
      ),
    );
  }
}
