import 'package:flutter/material.dart';
import '../../../../../core/theme/app_spacing.dart';

/// Banner gradient ungu untuk ajak user melengkapi profil.
class ProfileIncompleteBanner extends StatelessWidget {
  final VoidCallback onComplete;
  const ProfileIncompleteBanner({super.key, required this.onComplete});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(AppSpacing.xl),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF667EEA).withValues(alpha: 0.4),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Stack(
      children: [
        Positioned(
          right: -20, top: -20,
          child: Container(
            width: 100, height: 100,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.1)),
          ),
        ),
        Positioned(
          left: -10, bottom: -15,
          child: Container(
            width: 60, height: 60,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.08)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Lengkapi Profil Anda', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                        const SizedBox(height: 4),
                        Text('Tambahkan informasi diri untuk pengalaman terbaik.', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85), height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: onComplete,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Isi Sekarang', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF667EEA))),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded, color: Color(0xFF667EEA), size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}