import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as xl;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/firebase/firebase_service.dart';
import '../../../../core/firebase/firestore_schema.dart';
import '../../../../core/network/rate_limiter.dart';
import '../domain/admin_models.dart';
import '../domain/admin_repository.dart';

/// Implementasi AdminRepository
/// Query menggunakan collectionGroup untuk akses cross-user
class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl()
    : _db = FirebaseService.instance.firestore,
      _limiter = RateLimiter();

  final FirebaseFirestore _db;
  final RateLimiter _limiter;

  // ─── Stats ────────────────────────────────────────────────────

  @override
  Future<AdminStats> getStats() async {
    if (!_limiter.allow(RateLimitKeys.queryAdminData)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    try {
      // Ambil semua dokumen children dari semua user via collectionGroup
      final snap = await _db.collectionGroup(FirestoreSchema.children).get();

      int total = 0;
      int gizibaik = 0;
      int gizikurang = 0;
      int giziburuk = 0;

      // Untuk tiap anak, cari latest growth record
      for (final childDoc in snap.docs) {
        total++;
        final childId = childDoc.id;
        final parentUid =
            childDoc.data()[FirestoreSchema.fParentUid] as String?;
        if (parentUid == null) continue;

        final growthSnap =
            await _db
                .collection(FirestoreSchema.users)
                .doc(parentUid)
                .collection(FirestoreSchema.children)
                .doc(childId)
                .collection(FirestoreSchema.growthRecords)
                .orderBy(FirestoreSchema.fMeasuredAt, descending: true)
                .limit(1)
                .get();

        if (growthSnap.docs.isEmpty) continue;
        final status =
            growthSnap.docs.first.data()[FirestoreSchema.fNutritionalStatus]
                as String?;

        switch (status) {
          case 'good':
            gizibaik++;
          case 'under':
            gizikurang++;
          case 'severe':
            giziburuk++;
        }
      }

      return AdminStats(
        total: total,
        gizibaik: gizibaik,
        gizikurang: gizikurang,
        giziburuk: giziburuk,
      );
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal mengambil statistik: ${e.message}');
    }
  }

  // ─── Paginated Children List ──────────────────────────────────

  @override
  Future<({List<AdminChildEntry> entries, dynamic lastDoc, bool hasMore})>
  getChildrenPage({
    dynamic lastDoc,
    String? searchQuery,
    String? statusFilter,
  }) async {
    if (!_limiter.allow(RateLimitKeys.queryAdminData)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    try {
      // Base query — semua anak dari semua user
      Query<Map<String, dynamic>> query = _db
          .collectionGroup(FirestoreSchema.children)
          .orderBy(FirestoreSchema.fName);

      // Paginasi — startAfterDocument saat bukan halaman pertama
      if (lastDoc != null && lastDoc is DocumentSnapshot) {
        query = query.startAfterDocument(lastDoc);
      }

      // Ambil page size + 1 untuk tahu apakah masih ada halaman berikutnya
      query = query.limit(AppConstants.pageSize + 1);

      final snap = await query.get();
      final hasMore = snap.docs.length > AppConstants.pageSize;
      final docs =
          hasMore ? snap.docs.take(AppConstants.pageSize).toList() : snap.docs;

      final entries = await Future.wait(docs.map(_buildEntry));
      final filteredEntries = _applyFilters(
        entries,
        searchQuery: searchQuery,
        statusFilter: statusFilter,
      );

      return (
        entries: filteredEntries,
        lastDoc: docs.isNotEmpty ? docs.last : null,
        hasMore: hasMore,
      );
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal mengambil data anak: ${e.message}');
    }
  }

  // ─── Export PDF ────────────────────────────────────────────────

  @override
  Future<Uint8List> exportPdf(List<AdminChildEntry> data) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header:
            (ctx) => pw.Text(
              'Laporan Data Anak — Growmon',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
            ),
        build:
            (ctx) => [
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: [
                  'No',
                  'Nama Anak',
                  'Nama Ibu',
                  'Usia (bln)',
                  'Status Gizi',
                  'KPSP',
                ],
                data:
                    data.asMap().entries.map((e) {
                      final i = e.key + 1;
                      final child = e.value;
                      return [
                        '$i',
                        child.childName,
                        child.parentName,
                        '${child.ageMonths}',
                        child.nutritionLabel,
                        child.kpspLabel,
                      ];
                    }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 9,
                ),
                cellStyle: const pw.TextStyle(fontSize: 8),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFFF06292), // primary pink
                ),
                border: pw.TableBorder.all(width: 0.5),
                columnWidths: {
                  0: const pw.FixedColumnWidth(24),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(2),
                  3: const pw.FixedColumnWidth(48),
                  4: const pw.FlexColumnWidth(1.5),
                  5: const pw.FlexColumnWidth(1.5),
                },
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                'Total: ${data.length} anak',
                style: const pw.TextStyle(fontSize: 9),
              ),
            ],
      ),
    );

    return doc.save();
  }

  // ─── Export Excel ──────────────────────────────────────────────

  @override
  Future<List<int>> exportExcel(List<AdminChildEntry> data) async {
    final excel = xl.Excel.createExcel();
    final sheet = excel['Data Anak'];
    // Hapus default sheet
    excel.delete('Sheet1');

    // Header row
    final headers = [
      'No',
      'Nama Anak',
      'Nama Ibu',
      'Usia (bulan)',
      'Jenis Kelamin',
      'Status Gizi',
      'Hasil KPSP',
    ];
    sheet.appendRow(headers.map((h) => xl.TextCellValue(h)).toList());

    // Data rows
    for (var i = 0; i < data.length; i++) {
      final child = data[i];
      sheet.appendRow([
        xl.IntCellValue(i + 1),
        xl.TextCellValue(child.childName),
        xl.TextCellValue(child.parentName),
        xl.IntCellValue(child.ageMonths),
        xl.TextCellValue(child.gender == 'L' ? 'Laki-laki' : 'Perempuan'),
        xl.TextCellValue(child.nutritionLabel),
        xl.TextCellValue(child.kpspLabel),
      ]);
    }

    return excel.encode() ?? [];
  }

  // ─── Helpers ──────────────────────────────────────────────────

  Future<AdminChildEntry> _buildEntry(
    QueryDocumentSnapshot<Map<String, dynamic>> childDoc,
  ) async {
    final data = childDoc.data();
    final childId = childDoc.id;
    final parentUid = data[FirestoreSchema.fParentUid] as String? ?? '';
    final childName = data[FirestoreSchema.fName] as String? ?? '-';
    final ageMonths = _calcAgeMonths(
      data[FirestoreSchema.fBirthDate] as String?,
    );
    final gender = data[FirestoreSchema.fGender] as String? ?? 'L';

    // Nama orang tua dari dokumen user
    String parentName = '-';
    try {
      final parentDoc =
          await _db.collection(FirestoreSchema.users).doc(parentUid).get();
      parentName =
          parentDoc.data()?[FirestoreSchema.fFullName] as String? ?? '-';
    } catch (_) {}

    // Status gizi dari latest growth record
    String? nutritionalStatus;
    String? kpspInterpretation;
    DateTime? lastMeasuredAt;

    try {
      final growthSnap =
          await _db
              .collection(FirestoreSchema.users)
              .doc(parentUid)
              .collection(FirestoreSchema.children)
              .doc(childId)
              .collection(FirestoreSchema.growthRecords)
              .orderBy(FirestoreSchema.fMeasuredAt, descending: true)
              .limit(1)
              .get();

      if (growthSnap.docs.isNotEmpty) {
        final g = growthSnap.docs.first.data();
        nutritionalStatus = g[FirestoreSchema.fNutritionalStatus] as String?;
        lastMeasuredAt = DateTime.tryParse(
          g[FirestoreSchema.fMeasuredAt] as String? ?? '',
        );
      }
    } catch (_) {}

    try {
      final kpspSnap =
          await _db
              .collection(FirestoreSchema.users)
              .doc(parentUid)
              .collection(FirestoreSchema.children)
              .doc(childId)
              .collection(FirestoreSchema.kpspResults)
              .orderBy(FirestoreSchema.fEvaluatedAt, descending: true)
              .limit(1)
              .get();

      if (kpspSnap.docs.isNotEmpty) {
        kpspInterpretation =
            kpspSnap.docs.first.data()[FirestoreSchema.fInterpretation]
                as String?;
      }
    } catch (_) {}

    return AdminChildEntry(
      childId: childId,
      childName: childName,
      parentName: parentName,
      parentUid: parentUid,
      ageMonths: ageMonths,
      gender: gender,
      nutritionalStatus: nutritionalStatus,
      kpspInterpretation: kpspInterpretation,
      lastMeasuredAt: lastMeasuredAt,
    );
  }

  List<AdminChildEntry> _applyFilters(
    List<AdminChildEntry> entries, {
    String? searchQuery,
    String? statusFilter,
  }) {
    var result = entries;

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result =
          result.where((e) {
            return e.childName.toLowerCase().contains(q) ||
                e.parentName.toLowerCase().contains(q);
          }).toList();
    }

    if (statusFilter != null) {
      result =
          result.where((e) => e.nutritionalStatus == statusFilter).toList();
    }

    return result;
  }

  int _calcAgeMonths(String? birthDateStr) {
    if (birthDateStr == null) return 0;
    final birth = DateTime.tryParse(birthDateStr);
    if (birth == null) return 0;
    final now = DateTime.now();
    return (now.year - birth.year) * 12 + (now.month - birth.month);
  }
}
