import 'package:flutter/foundation.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as xl;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/zscore_calculator.dart';
import '../domain/admin_models.dart';
import '../domain/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  AdminRepositoryImpl() : _db = FirebaseService.instance.firestore;
  final FirebaseFirestore _db;


  @override
  Future<AdminStats> getStats() async => AdminStats.empty;

  AdminStats computeStatsFromEntries(List<AdminChildEntry> entries) {
    int gb = 0, gk = 0, gbr = 0, bgl = 0, gl = 0, ob = 0, bd = 0;
    for (final e in entries) {
      switch (e.weightForHeightStatus) {
        case 'normal':
        case 'good':
          gb++;
          break;
        case 'wasted':
        case 'underweight':
          gk++;
          break;
        case 'severelyWasted':
        case 'severe':
          gbr++;
          break;
        case 'possibleOverweight':
          bgl++;
          break;
        case 'overweight':
          gl++;
          break;
        case 'obese':
          ob++;
          break;
        default:
          bd++;
      }
    }
    return AdminStats(
      total: entries.length,
      gizibaik: gb,
      gizikurang: gk,
      giziburuk: gbr,
      berisikogizilebih: bgl,
      gizilebih: gl,
      obesitas: ob,
      belumDiukur: bd,
    );
  }


  @override
  Future<({List<AdminChildEntry> entries, dynamic lastDoc, bool hasMore})>
  getChildrenPage({
    dynamic lastDoc,
    String? searchQuery,
    String? statusFilter,
    String? cityFilter,
    String? provinceFilter,
    String? kecamatanFilter,
    String? kelurahanFilter,
    String? sortBy,
  }) async {
    try {
      final snap = await _db
          .collectionGroup(FirestoreSchema.children)
          .get(const GetOptions(source: Source.serverAndCache));

      if (snap.docs.isEmpty) {
        return (entries: <AdminChildEntry>[], lastDoc: null, hasMore: false);
      }

      final docs = List.of(snap.docs);
      const hasMore = false;
      final nextOffset = docs.length;

      final uids = <String>{};
      for (final d in docs) {
        final u = d.data()[FirestoreSchema.fParentUid] as String?;
        if (u != null && u.isNotEmpty) uids.add(u);
      }
      final pc = <String, Map<String, dynamic>>{};
      await Future.wait(
        uids.map((u) async {
          try {
            final p = await _db
                .collection(FirestoreSchema.users)
                .doc(u)
                .get(const GetOptions(source: Source.serverAndCache));
            if (p.exists) pc[u] = p.data()!;
          } catch (_) {}
        }),
      );

      final entries = <AdminChildEntry>[];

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
            province: pd?[FirestoreSchema.fProvince] as String?,
            district: pd?[FirestoreSchema.fDistrict] as String? ?? pd?['kecamatan'] as String?,
            village: pd?[FirestoreSchema.fVillage] as String? ?? pd?['kelurahan'] as String?,
            weightForHeight: null,
            weightForHeightStatus: null,
            kpspInterpretation: null,
            lastMeasuredAt: null,
            createdAt: d[FirestoreSchema.fCreatedAt] is Timestamp
                ? (d[FirestoreSchema.fCreatedAt] as Timestamp).toDate()
                : (d[FirestoreSchema.fCreatedAt] != null
                    ? DateTime.tryParse(d[FirestoreSchema.fCreatedAt].toString())
                    : null),
          ),
        );
      }

      var filteredEntries = entries;
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        filteredEntries = filteredEntries.where((x) =>
          x.childName.toLowerCase().contains(q) ||
          x.parentName.toLowerCase().contains(q)
        ).toList();
      }
      if (statusFilter != null && statusFilter.isNotEmpty) {
        filteredEntries = filteredEntries.where((x) =>
          x.weightForHeightStatus == statusFilter || x.bbtbLabel == statusFilter
        ).toList();
      }
      if (provinceFilter != null && provinceFilter.isNotEmpty) {
        filteredEntries = filteredEntries.where((x) => x.province?.toLowerCase() == provinceFilter.toLowerCase()).toList();
      }
      if (cityFilter != null && cityFilter.isNotEmpty) {
        filteredEntries = filteredEntries.where((x) => x.city?.toLowerCase() == cityFilter.toLowerCase()).toList();
      }
      if (kecamatanFilter != null && kecamatanFilter.isNotEmpty) {
        filteredEntries = filteredEntries.where((x) => x.district?.toLowerCase() == kecamatanFilter.toLowerCase()).toList();
      }
      if (kelurahanFilter != null && kelurahanFilter.isNotEmpty) {
        filteredEntries = filteredEntries.where((x) => x.village?.toLowerCase() == kelurahanFilter.toLowerCase()).toList();
      }

      if (sortBy == 'oldest') {
        filteredEntries.sort((a, b) {
          final aTime = a.createdAt;
          final bTime = b.createdAt;
          if (aTime != null && bTime != null) return aTime.compareTo(bTime);
          return 0;
        });
      } else {
        filteredEntries.sort((a, b) {
          final aTime = a.createdAt;
          final bTime = b.createdAt;
          if (aTime != null && bTime != null) return bTime.compareTo(aTime);
          return 0;
        });
      }

      return (entries: filteredEntries, lastDoc: nextOffset, hasMore: hasMore);
    } on FirebaseException catch (e) {
      debugPrint('❌ [AdminRepository] FirebaseException: code=${e.code}, msg=${e.message}');
      debugPrint('❌ [AdminRepository] stackTrace: ${e.stackTrace}');
      throw NetworkException('Gagal mengambil data: ${e.message}');
    } catch (e, st) {
      debugPrint('❌ [AdminRepository] Unexpected error: $e');
      debugPrint('❌ [AdminRepository] stackTrace: $st');
      throw NetworkException('Terjadi kesalahan: $e');
    }
  }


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


  @override
  Future<Uint8List> exportPdf(List<AdminChildEntry> data) async {
    final doc = pw.Document();
    final now = DateFormat('dd MMMM yyyy, HH:mm').format(DateTime.now());
    int gb = 0, gk = 0, gbr = 0, bgl = 0, gl = 0, ob = 0, bd = 0;
    for (final e in data) {
      switch (e.weightForHeightStatus) {
        case 'normal':
        case 'good': gb++; break;
        case 'wasted':
        case 'underweight': gk++; break;
        case 'severelyWasted':
        case 'severe': gbr++; break;
        case 'possibleOverweight': bgl++; break;
        case 'overweight': gl++; break;
        case 'obese': ob++; break;
        default: bd++;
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
                      'Growmon - Pemantauan Tumbuh Kembang',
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
                  'Usia (Bulan)',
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
                        (c.gender.trim().toLowerCase().startsWith('l') || c.gender.trim().toLowerCase() == 'male') ? 'L' : 'P',
                        '${c.ageMonths}',
                        c.bbtbLabel,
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
                cellDecoration: (int colIndex, dynamic cellValue, int rowIndex) {
                  if (rowIndex > 0 && rowIndex % 2 == 0) {
                    return const pw.BoxDecoration(
                      color: PdfColor.fromInt(0xFFFFEBEE),
                    );
                  }
                  return const pw.BoxDecoration();
                },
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
                    _ps('Berisiko Gizi Lebih', '$bgl'),
                    _ps('Gizi Lebih', '$gl'),
                    _ps('Obesitas', '$ob'),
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


  /// Helper: thin border with hex color string
  xl.Border _border([String color = 'FF000000']) =>
      xl.Border(borderColorHex: color.excelColor);

  @override
  Future<List<int>> exportExcel(List<AdminChildEntry> data) async {
    final excel = xl.Excel.createExcel();
    final sheet = excel['Data Anak Growmon'];
    excel.delete('Sheet1');

    sheet.appendRow([xl.TextCellValue('LAPORAN DATA ANAK — GROWMON')]);
    sheet.appendRow([
      xl.TextCellValue(
        'Dicetak: ${DateFormat('dd MMMM yyyy, HH:mm').format(DateTime.now())}  •  Growmon — Pemantauan Tumbuh Kembang',
      ),
    ]);
    sheet.appendRow([]);

    final headers = [
      'No', 'Nama Anak', 'Jenis Kelamin', 'Usia (bulan)', 'Nama Ibu',
      'Kota/Kabupaten', 'Status Gizi', 'Hasil KPSP', 'Terakhir Diukur',
    ];
    final headerRowIdx = sheet.maxRows;

    final hdrBorder = _border('FFFFFFFF');
    sheet.appendRow(headers.map((h) => xl.TextCellValue(h)).toList());
    for (var col = 0; col < headers.length; col++) {
      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: headerRowIdx),
        xl.TextCellValue(headers[col]),
        cellStyle: xl.CellStyle(
          bold: true,
          fontSize: 11,
          fontColorHex: xl.ExcelColor.white,
          backgroundColorHex: xl.ExcelColor.fromHexString('FFAD2B57'),
          horizontalAlign: xl.HorizontalAlign.Center,
          verticalAlign: xl.VerticalAlign.Center,
          topBorder: hdrBorder,
          bottomBorder: hdrBorder,
          leftBorder: hdrBorder,
          rightBorder: hdrBorder,
        ),
      );
    }

    int gb = 0, gk = 0, gbr = 0, bgl = 0, gl = 0, ob = 0, bd = 0;
    final borderGray = _border('FFE5E7EB');

    for (var i = 0; i < data.length; i++) {
      final c = data[i];

      switch (c.weightForHeightStatus) {
        case 'normal':
        case 'good': gb++; break;
        case 'wasted':
        case 'underweight': gk++; break;
        case 'severelyWasted':
        case 'severe': gbr++; break;
        case 'possibleOverweight': bgl++; break;
        case 'overweight': gl++; break;
        case 'obese': ob++; break;
        default: bd++;
      }

      String lastMeasured = '-';
      if (c.lastMeasuredAt != null) {
        lastMeasured = DateFormat('dd/MM/yyyy').format(c.lastMeasuredAt!);
      }

      final rowIdx = sheet.maxRows;
      final List<xl.CellValue?> values = [
        xl.IntCellValue(i + 1),
        xl.TextCellValue(c.childName),
        xl.TextCellValue((c.gender.trim().toLowerCase().startsWith('l') || c.gender.trim().toLowerCase() == 'male') ? 'Laki-laki' : 'Perempuan'),
        xl.TextCellValue('${c.ageMonths}'),
        xl.TextCellValue(c.parentName),
        xl.TextCellValue(c.city ?? '-'),
        xl.TextCellValue(c.bbtbLabel),
        xl.TextCellValue(c.kpspLabel),
        xl.TextCellValue(lastMeasured),
      ];
      sheet.appendRow(values);

      for (var col = 0; col < values.length; col++) {
        sheet.updateCell(
          xl.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIdx),
          values[col],
          cellStyle: xl.CellStyle(
            fontSize: 10,
            horizontalAlign: col == 0 ? xl.HorizontalAlign.Center : xl.HorizontalAlign.Left,
            verticalAlign: xl.VerticalAlign.Center,
            topBorder: borderGray,
            bottomBorder: borderGray,
            leftBorder: borderGray,
            rightBorder: borderGray,
          ),
        );
      }
    }//

    const sumLabelCol = 10;
    const sumValueCol = 11;
    final borderSum = _border('FFD1D5DB');

    final summaryRows = [
      ('Ringkasan Status Gizi', null),
      ('Total Anak',   data.length),
      ('Gizi Baik',    gb),
      ('Gizi Kurang',  gk),
      ('Gizi Buruk',   gbr),
      ('Berisiko Gizi Lebih', bgl),
      ('Gizi Lebih',   gl),
      ('Obesitas',     ob),
      ('Belum Diukur', bd),
    ];

    for (var si = 0; si < summaryRows.length; si++) {
      final (label, count) = summaryRows[si];
      final isTitle = si == 0;
      final row = headerRowIdx + si;

      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: sumLabelCol, rowIndex: row),
        xl.TextCellValue(label),
        cellStyle: xl.CellStyle(
          bold: isTitle,
          fontSize: isTitle ? 11 : 10,
          horizontalAlign: xl.HorizontalAlign.Left,
          verticalAlign: xl.VerticalAlign.Center,
          topBorder: borderSum,
          bottomBorder: borderSum,
          leftBorder: borderSum,
          rightBorder: borderSum,
        ),
      );

      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: sumValueCol, rowIndex: row),
        count != null ? xl.IntCellValue(count) : xl.TextCellValue(''),
        cellStyle: xl.CellStyle(
          bold: false,
          fontSize: 10,
          horizontalAlign: xl.HorizontalAlign.Center,
          verticalAlign: xl.VerticalAlign.Center,
          topBorder: borderSum,
          bottomBorder: borderSum,
          leftBorder: borderSum,
          rightBorder: borderSum,
        ),
      );
    }

    sheet.setColumnWidth(0, 6);
    sheet.setColumnWidth(1, 22);
    sheet.setColumnWidth(2, 14);
    sheet.setColumnWidth(3, 12);
    sheet.setColumnWidth(4, 22);
    sheet.setColumnWidth(5, 20);
    sheet.setColumnWidth(6, 16);
    sheet.setColumnWidth(7, 14);
    sheet.setColumnWidth(8, 16);
    sheet.setColumnWidth(9, 4);
    sheet.setColumnWidth(10, 22);
    sheet.setColumnWidth(11, 10);

    return excel.encode() ?? [];
  }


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
    if (statusFilter != null && statusFilter.isNotEmpty) {
      r = r.where((x) => x.weightForHeightStatus == statusFilter || x.bbtbLabel == statusFilter).toList();
    }
    if (cityFilter != null && cityFilter.isNotEmpty) {
      r =
          r
              .where((x) => x.city?.toLowerCase() == cityFilter.toLowerCase())
              .toList();
    }
    return r;
  }


  /// Fetch growth and KPSP data for a single child (for lazy loading)
  Future<
    ({
      String? weightForHeight,
      String? weightForHeightStatus,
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
      num? wfhForReturn;

      if (results[0].docs.isNotEmpty) {
        final g = results[0].docs.first.data();
        final wfhValue = g[FirestoreSchema.fZscoreWfl] as num?;
        if (wfhValue != null) {
          wfhForReturn = wfhValue;
          final result = ZScoreCalculator.instance.interpretWeightForHeight(wfhValue.toDouble());
          ns = result.status.name;
        }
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
        weightForHeight: wfhForReturn?.toString(),
        weightForHeightStatus: ns,
        kpspInterpretation: ki,
        lastMeasuredAt: lm,
      );
    } catch (e) {
      debugPrint(
        '❌ [AdminRepository] Error fetching health data for child $childId: $e',
      );
      return (
        weightForHeight: null,
        weightForHeightStatus: null,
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

  @override
  Future<AdminChildDetail?> fetchChildDetail(String parentUid, String childId) async {
    try {
      final base = _db
          .collection(FirestoreSchema.users)
          .doc(parentUid)
          .collection(FirestoreSchema.children)
          .doc(childId);

      final results = await Future.wait([
        base.get(),
        base.collection(FirestoreSchema.growthRecords)
            .orderBy(FirestoreSchema.fMeasuredAt, descending: true)
            .get(),
        base.collection(FirestoreSchema.kpspResults)
            .orderBy(FirestoreSchema.fEvaluatedAt, descending: true)
            .get(),
      ]);

      final childDoc = results[0] as DocumentSnapshot;
      if (!childDoc.exists) return null;

      final d = childDoc.data() as Map<String, dynamic>;
      final growthSnap = results[1] as QuerySnapshot;
      final kpspSnap = results[2] as QuerySnapshot;

      final bdRaw = d[FirestoreSchema.fBirthDate];
      final DateTime? bdDate = bdRaw is Timestamp
          ? bdRaw.toDate()
          : (bdRaw is String && bdRaw.isNotEmpty ? DateTime.tryParse(bdRaw) : null);
      final now = DateTime.now();
      final age = bdDate != null
          ? (now.year - bdDate.year) * 12 + (now.month - bdDate.month)
          : 0;

      final growthRecords = growthSnap.docs.map((doc) {
        final rawData = doc.data();
        if (rawData == null) {
          return const AdminGrowthRecord(
            date: null, weight: null, height: null,
            nutritionalStatus: null, weightForAge: null, weightForHeight: null,
            weightForHeightStatus: null, heightForAge: null, ageMonths: null,
          );
        }
        final data = rawData as Map<String, dynamic>;
        return AdminGrowthRecord(
          date: data[FirestoreSchema.fMeasuredAt] is Timestamp
              ? (data[FirestoreSchema.fMeasuredAt] as Timestamp).toDate()
              : null,
          weight: (data[FirestoreSchema.fWeightKg] as num?)?.toDouble(),
          height: (data[FirestoreSchema.fHeightCm] as num?)?.toDouble(),
          nutritionalStatus: data[FirestoreSchema.fNutritionalStatus] as String?,
          weightForAge: data[FirestoreSchema.fZscoreWfa]?.toString(),
          weightForHeight: data[FirestoreSchema.fZscoreWfl]?.toString(),
          weightForHeightStatus: _calcWfhStatus(data[FirestoreSchema.fZscoreWfl]),
          heightForAge: data[FirestoreSchema.fZscoreLhfa]?.toString(),
          ageMonths: data[FirestoreSchema.fAgeMonths] as int?,
        );
      }).toList();

      final kpspRecords = kpspSnap.docs.map((doc) {
        final rawData = doc.data();
        if (rawData == null) {
          return AdminKpspRecord(date: null, score: 0, interpretation: null);
        }
        final data = rawData as Map<String, dynamic>;
        return AdminKpspRecord(
          date: data[FirestoreSchema.fEvaluatedAt] is Timestamp
              ? (data[FirestoreSchema.fEvaluatedAt] as Timestamp).toDate()
              : null,
          score: data[FirestoreSchema.fScore] as int? ?? 0,
          interpretation: data[FirestoreSchema.fInterpretation] as String?,
        );
      }).toList();

      return AdminChildDetail(
        childId: childId,
        childName: d[FirestoreSchema.fName] as String? ?? '-',
        childGender: d[FirestoreSchema.fGender] as String? ?? 'L',
        ageMonths: age,
        city: d[FirestoreSchema.fCity] as String?,
        immunizations: List<String>.from(d[FirestoreSchema.fImmunizations] ?? []),
        growthRecords: growthRecords,
        kpspRecords: kpspRecords,
      );
    } catch (e) {
      debugPrint('❌ [AdminRepository] Error fetching child detail: $e');
      return null;
    }
  }

  String? _calcWfhStatus(dynamic zscore) {
    if (zscore == null) return null;
    final z = (zscore is num) ? zscore.toDouble() : double.tryParse(zscore.toString());
    if (z == null) return null;
    if (z < -3) return 'severelyWasted';
    if (z >= -3 && z < -2) return 'wasted';
    if (z >= -2 && z <= 1) return 'normal';
    if (z > 1 && z <= 2) return 'possibleOverweight';
    if (z > 2 && z <= 3) return 'overweight';
    if (z > 3) return 'obese';
    return null;
  }

  @override
  Future<Map<String, dynamic>?> getParentProfile(String parentUid) async {
    try {
      final doc = await _db.collection(FirestoreSchema.users).doc(parentUid).get();
      if (!doc.exists) return null;
      return doc.data();
    } catch (e) {
      debugPrint('❌ [AdminRepository] Error fetching parent profile: $e');
      return null;
    }
  }
}
