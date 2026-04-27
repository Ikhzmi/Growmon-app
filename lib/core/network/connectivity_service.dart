import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service untuk memantau status koneksi internet secara realtime
/// Dev B bisa subscribe ke [isOnline] untuk menampilkan banner offline
class ConnectivityService {
  ConnectivityService._() {
    _initialize();
  }

  static ConnectivityService? _instance;
  static ConnectivityService get instance =>
      _instance ??= ConnectivityService._();

  final _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();

  bool _isOnline = true;

  bool get currentStatus => _isOnline;

  /// Stream status koneksi — `true` = online, `false` = offline
  Stream<bool> get isOnline => _controller.stream;

  void _initialize() {
    _connectivity.onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online != _isOnline) {
        _isOnline = online;
        _controller.add(online);
      }
    });

    // Cek status awal
    _checkInitialStatus();
  }

  Future<void> _checkInitialStatus() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _isOnline = results.any((r) => r != ConnectivityResult.none);
      _controller.add(_isOnline);
    } catch (_) {
      _isOnline = false;
      _controller.add(false);
    }
  }

  void dispose() {
    _controller.close();
  }
}
