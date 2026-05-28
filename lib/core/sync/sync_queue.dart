import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../cache/cache_keys.dart';

/// Tipe operasi yang bisa di-queue
enum SyncOperationType {
  createGrowthRecord,
  updateGrowthRecord,
  deleteGrowthRecord,
  createKpspResult,
  updateUserProfile,
  createChild,
  updateChild,
  deleteChild,
}

/// Model satu operasi yang perlu di-sync ke Firestore
/// Disimpan di Hive saat offline, dieksekusi saat online
class SyncOperation {
  const SyncOperation({
    required this.id,
    required this.type,
    required this.payload,
    required this.path,
    this.retryCount = 0,
    this.createdAt,
  });

  final String id;
  final SyncOperationType type;
  final Map<String, dynamic> payload;
  final String path;
  final int retryCount;
  final DateTime? createdAt;

  SyncOperation copyWith({int? retryCount}) {
    return SyncOperation(
      id: id,
      type: type,
      payload: payload,
      path: path,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type.name,
    'payload': _serializePayloadValue(payload),
    'path': path,
    'retryCount': retryCount,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory SyncOperation.fromMap(Map<String, dynamic> map) {
    return SyncOperation(
      id: map['id'] as String,
      type: SyncOperationType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => SyncOperationType.createGrowthRecord,
      ),
      payload: Map<String, dynamic>.from(
        _deserializePayloadValue(map['payload']) as Map,
      ),
      path: map['path'] as String,
      retryCount: (map['retryCount'] as int?) ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String)
          : null,
    );
  }

  String toJson() => jsonEncode(toMap());
  factory SyncOperation.fromJson(String source) =>
      SyncOperation.fromMap(jsonDecode(source) as Map<String, dynamic>);
}

/// Storage untuk queue operasi offline (Hive-backed)
class SyncQueue {
  SyncQueue._();
  static SyncQueue? _instance;
  static SyncQueue get instance => _instance ??= SyncQueue._();

  Box<dynamic>? get _box {
    try {
      return Hive.box(CacheKeys.boxSyncQueue);
    } catch (_) {
      return null;
    }
  }

  Future<void> enqueue(SyncOperation op) async {
    await _box?.put(op.id, op.toJson());
  }

  Future<void> update(SyncOperation op) async {
    await _box?.put(op.id, op.toJson());
  }

  Future<void> remove(String id) async {
    await _box?.delete(id);
  }

  List<SyncOperation> getAll() {
    final box = _box;
    if (box == null) return [];
    return box.values.map((v) => SyncOperation.fromJson(v as String)).toList()
      ..sort(
        (a, b) =>
            (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)),
      );
  }

  Future<void> clear() async {
    await _box?.clear();
  }
}

dynamic _serializePayloadValue(dynamic value) {
  if (value is Timestamp) {
    return {
      '__type__': 'Timestamp',
      'seconds': value.seconds,
      'nanoseconds': value.nanoseconds,
    };
  } else if (value is DateTime) {
    return {
      '__type__': 'DateTime',
      'iso': value.toIso8601String(),
    };
  } else if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), _serializePayloadValue(v)));
  } else if (value is List) {
    return value.map(_serializePayloadValue).toList();
  }
  return value;
}

dynamic _deserializePayloadValue(dynamic value) {
  if (value is Map) {
    if (value.containsKey('__type__')) {
      final type = value['__type__'] as String;
      if (type == 'Timestamp') {
        final seconds = value['seconds'] as int;
        final nanoseconds = value['nanoseconds'] as int;
        return Timestamp(seconds, nanoseconds);
      } else if (type == 'DateTime') {
        final iso = value['iso'] as String;
        return DateTime.parse(iso);
      }
    }
    return value.map((k, v) => MapEntry(k.toString(), _deserializePayloadValue(v)));
  } else if (value is List) {
    return value.map(_deserializePayloadValue).toList();
  }
  return value;
}
