import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../features/auth/presentation/providers/notification_provider.dart';
import '../../../../../core/notifications/notification_service.dart';

/// Banner untuk minta user mengaktifkan notifikasi.
class NotificationPermissionBanner extends ConsumerWidget {
  const NotificationPermissionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(notificationPermissionStatusProvider);
    final status = statusAsync.valueOrNull;

    if (status == null || status == NotificationPermissionStatus.granted) {
      return const SizedBox.shrink();
    }

    final isPermanentlyDenied = status == NotificationPermissionStatus.permanentlyDenied;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 8),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(AppSpacing.lg),
        border: Border.all(color: const Color(0xFFFFCC02).withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: const Color(0xFFFFF0F5), borderRadius: BorderRadius.circular(10)),
            child: Icon(
              isPermanentlyDenied ? Icons.notifications_off_rounded : Icons.notifications_active_rounded,
              color: const Color(0xFFE91E8C), size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPermanentlyDenied ? 'Notifikasi Nonaktif' : 'Aktifkan Notifikasi',
                  style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1A0A12)),
                ),
                const SizedBox(height: 2),
                Text(
                  isPermanentlyDenied ? 'Izinkan notifikasi di pengaturan aplikasi.' : 'Terima pengingat tumbuh kembang & imunisasi.',
                  style: const TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 11.5, color: Color(0xFF5C3A4A), height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isPermanentlyDenied)
            IconButton(
              icon: const Icon(Icons.settings_rounded, color: Color(0xFF880E4F), size: 22),
              tooltip: 'Buka Pengaturan',
              onPressed: () async => await NotificationService.instance.openAppSettings(),
            )
          else
            FilledButton(
              onPressed: () async {
                await NotificationService.instance.requestPermission();
                ref.invalidate(notificationPermissionStatusProvider);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF880E4F),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 36),
              ),
              child: const Text('Aktifkan', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
        ],
      ),
    );
  }
}