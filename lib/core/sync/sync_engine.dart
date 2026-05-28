import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cache/cache_keys.dart';
import '../cache/hive_cache_service.dart';
import '../network/connectivity_service.dart';
import 'sync_queue.dart';

/// Engine untuk memproses antrian operasi yang tertunda saat offline
class SyncEngine {
  SyncEngine._(this._firestore, this._queue);

  final FirebaseFirestore _firestore;
  final SyncQueue _queue;

  static const int _maxRetry = 3;

  factory SyncEngine.create() {
    return SyncEngine._(FirebaseFirestore.instance, SyncQueue.instance);
  }

  /// Tambah operasi ke antrian
  Future<void> enqueue(SyncOperation op) async {
    await _queue.enqueue(op);
  }

  /// Proses semua operasi di antrian (dipanggil saat koneksi kembali)
  Future<void> processQueue() async {
    final ops = _queue.getAll();
    debugPrint('SyncEngine: Found ${ops.length} operations to sync');
    if (ops.isEmpty) return;

    for (final op in ops) {
      try {
        debugPrint('SyncEngine: Processing ${op.type} - ${op.id}');
        await _execute(op);
        await _queue.remove(op.id);
        debugPrint('SyncEngine: Successfully synced ${op.id}');
      } catch (e) {
        debugPrint('SyncEngine: Error syncing ${op.id}: $e');
        final updated = op.copyWith(retryCount: op.retryCount + 1);
        if (updated.retryCount >= _maxRetry) {
          debugPrint('SyncEngine: Max retries reached for ${op.id}, removing from queue');
          await _queue.remove(op.id);
        } else {
          await _queue.update(updated);
        }
      }
    }
  }

  Future<void> _execute(SyncOperation op) async {
    final docRef = _firestore.doc(op.path);
    switch (op.type) {
      case SyncOperationType.createGrowthRecord:
      case SyncOperationType.createKpspResult:
      case SyncOperationType.createChild:
        await docRef.set(op.payload);
        break;
      case SyncOperationType.updateGrowthRecord:
      case SyncOperationType.updateUserProfile:
      case SyncOperationType.updateChild:
        await docRef.update(op.payload);
        break;
      case SyncOperationType.deleteGrowthRecord:
      case SyncOperationType.deleteChild:
        await docRef.delete();
        break;
    }

    await _invalidateCacheForOp(op);
  }

  Future<void> _invalidateCacheForOp(SyncOperation op) async {
    final cache = HiveCacheService.instance;
    final childId = op.payload['child_id'] as String? ??
                   op.payload['childId'] as String?;

    switch (op.type) {
      case SyncOperationType.createGrowthRecord:
      case SyncOperationType.updateGrowthRecord:
      case SyncOperationType.deleteGrowthRecord:
        if (childId != null) {
          await Future.wait([
            cache.delete(CacheKeys.boxGrowthCache, CacheKeys.latestGrowthKey(childId)),
            cache.delete(CacheKeys.boxGrowthCache, CacheKeys.growthHistoryKey(childId)),
          ]);
        }
        break;
      case SyncOperationType.createKpspResult:
        if (childId != null) {
          await Future.wait([
            cache.delete(CacheKeys.boxKpspData, CacheKeys.kpspResultKey(childId)),
            cache.delete(CacheKeys.boxKpspData, '${CacheKeys.kpspResultKey(childId)}_history'),
          ]);
        }
        break;
      case SyncOperationType.createChild:
      case SyncOperationType.updateChild:
      case SyncOperationType.deleteChild:
        final parentUid = _extractParentUidFromPath(op.path);
        if (parentUid != null) {
          await cache.delete(CacheKeys.boxChildrenCache, CacheKeys.childrenKey(parentUid));
        }
        break;
      case SyncOperationType.updateUserProfile:
        break;
    }
  }

  String? _extractParentUidFromPath(String path) {
    final parts = path.split('/');
    if (parts.length >= 2 && parts[0] == 'users') {
      return parts[1];
    }
    return null;
  }

  int get pendingCount => _queue.getAll().length;
}

/// Riverpod provider untuk SyncEngine
final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine.create();
});

/// Otomatis process queue saat koneksi kembali online
final syncOnConnectProvider = Provider<void>((ref) {
  final engine = ref.watch(syncEngineProvider);
  ConnectivityService.instance.isOnline.listen((online) {
    if (online) engine.processQueue();
  });
});
