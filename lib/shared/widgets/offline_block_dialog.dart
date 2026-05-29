import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Menampilkan popup notifikasi kustom yang memblokir akses ke fitur tertentu saat offline.
/// Ketika tombol "Kembali" diklik, user akan dikembalikan ke screen sebelumnya.
void showOfflineBlockDialog(BuildContext context, {required String featureName}) {
  showDialog(
    context: context,
    barrierDismissible: false, // User tidak bisa menutup dengan klik luar
    builder: (BuildContext context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.wifi_off_rounded,
              color: Color(0xFF880E4F),
              size: 28,
            ),
            SizedBox(width: 12),
            Text(
              'Koneksi Offline',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ],
        ),
        content: Text(
          'Fitur $featureName memerlukan koneksi internet aktif. Silakan hubungkan perangkat Anda ke internet.',
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF880E4F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.of(context).pop();
              if (context.mounted) {
                context.pop();
              }
            },
            child: const Text('Kembali'),
          ),
        ],
      );
    },
  );
}
