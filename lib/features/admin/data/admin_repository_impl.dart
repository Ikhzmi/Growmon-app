import 'dart:typed_data';
import 'package:flutter/foundation.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as xl;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/admin_models.dart';
import '../domain/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl() : _db = FirebaseService.instance.firestore;
  final FirebaseFirestore _db;

  // ─── Stats (computed from entries, not separate query) ─────────

  @override
  Future<AdminStats> getStats() async => AdminStats.empty;

  AdminStats computeStatsFromEntries(List<AdminChildEntry> entries) {
    int gb = 0, gk = 0, gbr = 0, gl = 0, bd = 0;
    for (final e in entries) {
      switch (e.nutritionalStatus) {
        case 'good':
          gb++;
        case 'under':
          gk++;
        case 'severe':
          gbr++;
        case 'over' || 'obese' || 'risk':
          gl++;
        default:
          bd++;
      }
    }
    return AdminStats(
      total: entries.length,
      gizibaik: gb,
      gizikurang: gk,
      giziburuk: gbr,
      gizilebih: gl,
      belumDiukur: bd,
    );
  }

  // ─── Children Page ────────────────────────────────────────────

  @override
  Future<({List<AdminChildEntry> entries, dynamic lastDoc, bool hasMore})>
  getChildrenPage({
    dynamic lastDoc,
    String? searchQuery,
    String? statusFilter,
    String? cityFilter,
  }) async {
    try {
      debugPrint('🔵 [AdminRepository] getChildrenPage called');
      debugPrint(
        '🔵 [AdminRepository] lastDoc: $lastDoc, search: $searchQuery, status: $statusFilter, city: $cityFilter',
      );

      // Note: Collection group query without orderBy to avoid index requirement
      // We'll sort in memory after fetching
      var query = _db.collectionGroup(FirestoreSchema.children);

      if (lastDoc != null && lastDoc is DocumentSnapshot) {
        query = query.startAfterDocument(lastDoc);
      }
      query = query.limit(11);

      debugPrint('🔵 [AdminRepository] Executing Firestore query...');
      final snap = await query.get();
      debugPrint('✅ [AdminRepository] Fetched ${snap.docs.length} child docs');
      final hasMore = snap.docs.length > 10;
      final docs = hasMore ? snap.docs.take(10).toList() : snap.docs;

      if (docs.isEmpty) {
        debugPrint('⚠️ [AdminRepository] No documents found');
        return (entries: <AdminChildEntry>[], lastDoc: null, hasMore: false);
      }

      // Batch-fetch parent docs
      final uids = <String>{};
      for (final d in docs) {
        final u = d.data()[FirestoreSchema.fParentUid] as String?;
        if (u != null && u.isNotEmpty) uids.add(u);
      }
      final pc = <String, Map<String, dynamic>>{};
      for (final u in uids) {
        try {
          final p = await _db.collection(FirestoreSchema.users).doc(u).get();
          if (p.exists) pc[u] = p.data()!;
        } catch (_) {}
      }

      // Build entries — SKIP growth+kpsp for faster initial load
      final entries = <AdminChildEntry>[];

      debugPrint(
        '🔵 [AdminRepository] Building entries (skipping growth/KPSP for speed)...',
      );

      // Build entries WITHOUT growth/KPSP data for fast initial load
      for (final cd in docs) {
        final d = cd.data();
        final cid = cd.id;
        final uid = d[FirestoreSchema.fParentUid] as String? ?? '';
        final pd = pc[uid];

        entries.add(
          AdminChildEntry(
            childId: cid,
            childName: d[FirestoreSchema.fName] as String? ?? '-',
            parentName: pd?[FirestoreSchema.fFullName] as String? ?? '-',
            parentUid: uid,
            ageMonths: _age(d[FirestoreSchema.fBirthDate]),
            gender: d[FirestoreSchema.fGender] as String? ?? 'L',
            city: pd?[FirestoreSchema.fCity] as String?,
            nutritionalStatus: null, // Skip for speed
            kpspInterpretation: null, // Skip for speed
            lastMeasuredAt: null,
          ),
        );
      }

      debugPrint(
        '✅ [AdminRepository] Built ${entries.length} entries (fast mode)',
      );

      // Sort by child name in memory
      entries.sort((a, b) => a.childName.compareTo(b.childName));

      // Sort by name in memory
      entries.sort((a, b) => a.childName.compareTo(b.childName));

      final filtered = _filter(
        entries,
        searchQuery: searchQuery,
        statusFilter: statusFilter,
        cityFilter: cityFilter,
      );

      return (entries: filtered, lastDoc: docs.last, hasMore: hasMore);
    } on FirebaseException catch (e) {
      debugPrint('[Admin] ERROR: ${e.code} ${e.message}');
      throw NetworkException('Gagal mengambil data: ${e.message}');
    }
  }

  // ─── Cities ───────────────────────────────────────────────────

  @override
  Future<List<String>> getAllCities() async {
    try {
      final snap = await _db.collection(FirestoreSchema.users).get();
      final c = <String>{};
      for (final d in snap.docs) {
        final v = d.data()[FirestoreSchema.fCity] as String?;
        if (v != null && v.isNotEmpty) c.add(v);
      }
      return c.toList()..sort();
    } catch (_) {
      return [];
    }
  }

  // ─── Export PDF ───────────────────────────────────────────────

  @override
  Future<Uint8List> exportPdf(List<AdminChildEntry> data) async {
    final doc = pw.Document();
    final now = DateFormat('dd MMMM yyyy, HH:mm').format(DateTime.now());
    int gb = 0, gk = 0, gbr = 0, gl = 0, bd = 0;
    for (final e in data) {
      switch (e.nutritionalStatus) {
        case 'good':
          gb++;
        case 'under':
          gk++;
        case 'severe':
          gbr++;
        case 'over' || 'obese' || 'risk':
          gl++;
        default:
          bd++;
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(28),
        header:
            (ctx) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'LAPORAN DATA ANAK',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    pw.Text(
                      'Growmon — Pemantauan Tumbuh Kembang',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
                pw.Divider(thickness: 2),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Dicetak: $now  |  Total: ${data.length} anak',
                  style: const pw.TextStyle(fontSize: 9),
                ),
                pw.SizedBox(height: 8),
              ],
            ),
        footer:
            (ctx) => pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  '© 2026 Growmon',
                  style: const pw.TextStyle(fontSize: 7),
                ),
                pw.Text(
                  'Hal. ${ctx.pageNumber}/${ctx.pagesCount}',
                  style: const pw.TextStyle(fontSize: 7),
                ),
              ],
            ),
        build:
            (ctx) => [
              pw.TableHelper.fromTextArray(
                headers: [
                  'No',
                  'Nama Anak',
                  'Nama Ibu',
                  'Kota/Kab',
                  'JK',
                  'Usia',
                  'Status Gizi',
                  'KPSP',
                ],
                data:
                    data.asMap().entries.map((e) {
                      final c = e.value;
                      return [
                        '${e.key + 1}',
                        c.childName,
                        c.parentName,
                        c.city ?? '-',
                        c.gender == 'L' ? 'L' : 'P',
                        '${c.ageMonths}',
                        c.nutritionLabel,
                        c.kpspLabel,
                      ];
                    }).toList(),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 8,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFFAD2B57),
                ),
                cellStyle: const pw.TextStyle(fontSize: 7),
                cellAlignment: pw.Alignment.centerLeft,
                border: pw.TableBorder.all(
                  width: 0.5,
                  color: PdfColors.grey400,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    _ps('Total', '${data.length}'),
                    _ps('Gizi Baik', '$gb'),
                    _ps('Gizi Kurang', '$gk'),
                    _ps('Gizi Buruk', '$gbr'),
                    _ps('Gizi Lebih', '$gl'),
                    _ps('Belum Diukur', '$bd'),
                  ],
                ),
              ),
            ],
      ),
    );
    return doc.save();
  }

  pw.Widget _ps(String l, String v) => pw.Column(
    children: [
      pw.Text(
        v,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
      ),
      pw.SizedBox(height: 2),
      pw.Text(l, style: const pw.TextStyle(fontSize: 7)),
    ],
  );

  // ─── Export Excel ─────────────────────────────────────────────

  @override
  Future<List<int>> exportExcel(List<AdminChildEntry> data) async {
    final excel = xl.Excel.createExcel();
    final sheet = excel['Data Anak Growmon'];
    excel.delete('Sheet1');

    sheet.appendRow([xl.TextCellValue('LAPORAN DATA ANAK — GROWMON')]);
    sheet.appendRow([
      xl.TextCellValue(
        'Dicetak: ${DateFormat('dd MMMM yyyy, HH:mm').format(DateTime.now())}',
      ),
    ]);
    sheet.appendRow([]);

    final h = [
      'No',
      'Nama Anak',
      'Nama Ibu',
      'Kota/Kabupaten',
      'Jenis Kelamin',
      'Usia (bulan)',
      'Status Gizi',
      'Hasil KPSP',
    ];
    sheet.appendRow(h.map((x) => xl.TextCellValue(x)).toList());

    for (var i = 0; i < data.length; i++) {
      final c = data[i];
      sheet.appendRow([
        xl.IntCellValue(i + 1),
        xl.TextCellValue(c.childName),
        xl.TextCellValue(c.parentName),
        xl.TextCellValue(c.city ?? '-'),
        xl.TextCellValue(c.gender == 'L' ? 'Laki-laki' : 'Perempuan'),
        xl.IntCellValue(c.ageMonths),
        xl.TextCellValue(c.nutritionLabel),
        xl.TextCellValue(c.kpspLabel),
      ]);
    }

    int gb = 0, gk = 0, gbr = 0, gl = 0, bd = 0;
    for (final e in data) {
      switch (e.nutritionalStatus) {
        case 'good':
          gb++;
        case 'under':
          gk++;
        case 'severe':
          gbr++;
        case 'over' || 'obese' || 'risk':
          gl++;
        default:
          bd++;
      }
    }
    sheet.appendRow([]);
    sheet.appendRow([xl.TextCellValue('RINGKASAN')]);
    sheet.appendRow([xl.TextCellValue('Total'), xl.IntCellValue(data.length)]);
    sheet.appendRow([xl.TextCellValue('Gizi Baik'), xl.IntCellValue(gb)]);
    sheet.appendRow([xl.TextCellValue('Gizi Kurang'), xl.IntCellValue(gk)]);
    sheet.appendRow([xl.TextCellValue('Gizi Buruk'), xl.IntCellValue(gbr)]);
    sheet.appendRow([xl.TextCellValue('Gizi Lebih'), xl.IntCellValue(gl)]);
    sheet.appendRow([xl.TextCellValue('Belum Diukur'), xl.IntCellValue(bd)]);

    return excel.encode() ?? [];
  }

  // ─── Helpers ──────────────────────────────────────────────────

  List<AdminChildEntry> _filter(
    List<AdminChildEntry> e, {
    String? searchQuery,
    String? statusFilter,
    String? cityFilter,
  }) {
    var r = e;
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      r =
          r
              .where(
                (x) =>
                    x.childName.toLowerCase().contains(q) ||
                    x.parentName.toLowerCase().contains(q),
              )
              .toList();
    }
    if (statusFilter != null)
      r = r.where((x) => x.nutritionalStatus == statusFilter).toList();
    if (cityFilter != null && cityFilter.isNotEmpty) {
      r =
          r
              .where((x) => x.city?.toLowerCase() == cityFilter.toLowerCase())
              .toList();
    }
    return r;
  }

  // ─── Lazy Load Growth & KPSP Data ─────────────────────────────

  /// Fetch growth and KPSP data for a single child (for lazy loading)
  Future<
    ({
      String? nutritionalStatus,
      String? kpspInterpretation,
      DateTime? lastMeasuredAt,
    })
  >
  fetchChildHealthData(String parentUid, String childId) async {
    try {
      final base = _db
          .collection(FirestoreSchema.users)
          .doc(parentUid)
          .collection(FirestoreSchema.children)
          .doc(childId);

      final results = await Future.wait([
        base
            .collection(FirestoreSchema.growthRecords)
            .orderBy(FirestoreSchema.fMeasuredAt, descending: true)
            .limit(1)
            .get(),
        base
            .collection(FirestoreSchema.kpspResults)
            .orderBy(FirestoreSchema.fEvaluatedAt, descending: true)
            .limit(1)
            .get(),
      ]);

      String? ns;
      DateTime? lm;
      String? ki;

      if (results[0].docs.isNotEmpty) {
        final g = results[0].docs.first.data();
        ns = g[FirestoreSchema.fNutritionalStatus] as String?;
        final measuredAt = g[FirestoreSchema.fMeasuredAt];
        if (measuredAt is Timestamp) {
          lm = measuredAt.toDate();
        } else if (measuredAt is String) {
          lm = DateTime.tryParse(measuredAt);
        }
      }

      if (results[1].docs.isNotEmpty) {
        ki =
            results[1].docs.first.data()[FirestoreSchema.fInterpretation]
                as String?;
      }

      return (
        nutritionalStatus: ns,
        kpspInterpretation: ki,
        lastMeasuredAt: lm,
      );
    } catch (e) {
      debugPrint(
        '❌ [AdminRepository] Error fetching health data for child $childId: $e',
      );
      return (
        nutritionalStatus: null,
        kpspInterpretation: null,
        lastMeasuredAt: null,
      );
    }
  }

  int _age(dynamic birthDate) {
    if (birthDate == null) return 0;

    DateTime? b;
    if (birthDate is Timestamp) {
      b = birthDate.toDate();
    } else if (birthDate is String) {
      b = DateTime.tryParse(birthDate);
    }

    if (b == null) return 0;
    final n = DateTime.now();
    return (n.year - b.year) * 12 + (n.month - b.month);
  }
}
