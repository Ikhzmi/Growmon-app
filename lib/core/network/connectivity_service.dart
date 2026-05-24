import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Provider untuk memantau status koneksi secara realtime (true = online, false = offline)
/// Default value adalah false (offline) sampai connectivity check selesai
final connectivityStatusProvider = StateNotifierProvider<ConnectivityNotifier, bool>((ref) {
  return ConnectivityNotifier();
});

class ConnectivityNotifier extends StateNotifier<bool> {
  ConnectivityNotifier() : super(false) {
    _init();
  }

  Future<void> _init() async {
    _subscription = ConnectivityService.instance.isOnline.listen((online) {
      state = online;
    });
    await ConnectivityService.instance.initialCheckFuture;
    if (mounted) {
      state = ConnectivityService.instance.currentStatus;
    }
  }

  late final StreamSubscription<bool> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Service untuk memantau status koneksi internet secara realtime
class ConnectivityService {
  ConnectivityService._() {
    _initialize();
  }

  static ConnectivityService? _instance;
  static ConnectivityService get instance =>
      _instance ??= ConnectivityService._();

  final _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();

  /// Default ke false (offline) sampai connectivity check selesai
  bool _isOnline = false;

  /// Future yang menyelesaikan setelah initial check selesai
  late final Future<void> initialCheckFuture;

  bool get currentStatus => _isOnline;

  /// Stream status koneksi — `true` = online, `false` = offline
  Stream<bool> get isOnline => _controller.stream;

  void _initialize() {
    initialCheckFuture = _checkInitialStatus();

    _connectivity.onConnectivityChanged.listen((results) async {
      final hasInterface = results.any((r) => r != ConnectivityResult.none);
      final online = await _checkRealInternet(hasInterface);
      if (online != _isOnline) {
        _isOnline = online;
        _controller.add(online);
      }
    });

    Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        final results = await _connectivity.checkConnectivity();
        final hasInterface = results.any((r) => r != ConnectivityResult.none);
        final online = await _checkRealInternet(hasInterface);
        if (online != _isOnline) {
          _isOnline = online;
          _controller.add(online);
        }
      } catch (e) {
        if (_isOnline != false) {
          _isOnline = false;
          _controller.add(false);
        }
      }
    });
  }

  Future<void> _checkInitialStatus() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface = results.any((r) => r != ConnectivityResult.none);
      _isOnline = await _checkRealInternet(hasInterface);
      _controller.add(_isOnline);
    } catch (e) {
      _isOnline = false;
      _controller.add(false);
    }
  }

  Future<bool> _checkRealInternet(bool hasInterface) async {
    if (!hasInterface) return false;
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));
      if (result.isEmpty || result[0].rawAddress.isEmpty) return false;

      final response = await http.get(Uri.parse('https://clients3.google.com/generate_204'))
          .timeout(const Duration(seconds: 3));
      return response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  /// Melakukan pengecekan status internet secara langsung (realtime)
  Future<bool> checkConnectionRealtime() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface = results.any((r) => r != ConnectivityResult.none);
      final online = await _checkRealInternet(hasInterface);
      if (online != _isOnline) {
        _isOnline = online;
        _controller.add(online);
      }
      return online;
    } catch (e) {
      _isOnline = false;
      _controller.add(false);
      return false;
    }
  }

  void dispose() {
    _controller.close();
  }
}
