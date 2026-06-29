import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/cache/cache_keys.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/notification_provider.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen>
    with WidgetsBindingObserver {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  StreamSubscription<BoxEvent>? _boxSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNotifications();
    // Reaktif: reload daftar notif setiap kali box berubah (key user-specific)
    final box = Hive.box(CacheKeys.boxNotifications);
    _boxSub = box.watch(key: _boxKey).listen((_) => _loadNotifications());
  }

  @override
  void dispose() {
    _boxSub?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Auto-refresh notification list saat app resume dari background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadNotifications();
    }
  }

  // Key user-specific — isolasi notif antar akun
  String get _boxKey {
    final uid = ref.read(authRepositoryProvider).getCurrentUserId();
    return uid != null ? 'notif_list_v2_$uid' : 'notif_list_v2';
  }

  List<Map<String, dynamic>> _readBoxDirect() {
    try {
      final box = Hive.box(CacheKeys.boxNotifications);
      final raw = box.get(_boxKey);
      if (raw == null) return [];
      final decoded = jsonDecode(raw as String) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeBoxDirect(List<Map<String, dynamic>> list) async {
    final box = Hive.box(CacheKeys.boxNotifications);
    await box.put(_boxKey, jsonEncode(list));
  }

  /// Load + otomatis tandai semua dibaca saat halaman dibuka
  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    try {
      final list = _readBoxDirect();
      // Tandai semua sebagai sudah dibaca
      bool hasUnread = list.any((n) => !(n['isRead'] as bool? ?? false));
      if (hasUnread) {
        for (var n in list) {
          n['isRead'] = true;
        }
        await _writeBoxDirect(list);
      }
      if (!mounted) return;
      setState(() {
        _notifications = list;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearNotifications() async {
    setState(() => _notifications.clear());
    try {
      final box = Hive.box(CacheKeys.boxNotifications);
      await box.delete(_boxKey);
    } catch (_) {}
    // Sinkronkan badge di dashboard
    refreshUnreadCount(ref);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF880E4F),
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 22),
              tooltip: 'Hapus Semua',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => _ClearNotifDialog(
                    onConfirm: () {
                      Navigator.pop(ctx);
                      _clearNotifications();
                    },
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          _buildPermissionWarning(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                    ? _buildEmptyState()
                    : _buildNotificationList(_notifications),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionWarning() {
    final statusAsync = ref.watch(notificationPermissionStatusProvider);
    final status = statusAsync.valueOrNull;

    if (status == null ||
        status == NotificationPermissionStatus.granted) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFFFCC02).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_off_rounded,
            size: 20,
            color: Color(0xFFF57C00),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Notifikasi nonaktif. Pengingat tidak akan diterima.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF5C3A4A),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await NotificationService.instance.requestPermission();
              ref.invalidate(notificationPermissionStatusProvider);
            },
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
            child: const Text(
              'Aktifkan',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFFFCE4EC),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_rounded,
              color: Color(0xFFE91E8C),
              size: 48,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Tidak ada notifikasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A0A12),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Semua pemberitahuan baru akan muncul di sini.',
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF5C3A4A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationList(List<Map<String, dynamic>> items) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final item = items[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: (item['isRead'] ?? false) ? Colors.transparent : const Color(0xFFFFF0F5),
              width: 1.5,
            ),
          ),
          child: InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item['category'] ?? 'Pemberitahuan',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE91E8C),
                          ),
                        ),
                      ),
                      Text(
                        _formatTimestamp(item['timestamp'] as String?),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['title'] ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: (item['isRead'] ?? false) ? FontWeight.w600 : FontWeight.w800,
                      color: const Color(0xFF1A0A12),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item['body'] ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF5C3A4A),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatTimestamp(String? tsStr) {
    if (tsStr == null) return '';
    final dt = DateTime.tryParse(tsStr);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 1) {
      return 'Baru saja';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit yang lalu';
    } else if (diff.inHours < 24) {
      return '${diff.inHours} jam yang lalu';
    } else {
      return '${diff.inDays} hari yang lalu';
    }
  }
}

/// Dialog konfirmasi hapus notifikasi — style sama dengan dialog logout admin
class _ClearNotifDialog extends StatelessWidget {
  const _ClearNotifDialog({required this.onConfirm});
  final VoidCallback onConfirm;

  static const _primary = Color(0xFF880E4F);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.delete_sweep_rounded, color: _primary, size: 28),
          SizedBox(width: 12),
          Text('Hapus Notifikasi?', style: TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
      content: const Text(
        'Tindakan ini akan mengosongkan seluruh riwayat notifikasi Anda.',
        style: TextStyle(fontSize: 15),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: onConfirm,
          style: FilledButton.styleFrom(
            backgroundColor: _primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Hapus'),
        ),
      ],
    );
  }
}
