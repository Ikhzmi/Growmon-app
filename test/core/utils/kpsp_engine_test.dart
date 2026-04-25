// test/core/utils/kpsp_engine_test.dart
//
// Unit test KpspEngine — semua skenario skor KPSP
// Menggunakan initForTesting() untuk bypass Hive/asset
//
// Jalankan: flutter test test/core/utils/kpsp_engine_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:growmon_app/core/utils/kpsp_engine.dart';

Map<String, dynamic> _buildKpspJson() {
  List<Map<String, dynamic>> tenQ(int age) => List.generate(
    10,
    (i) => {
      'no': i + 1,
      'pemeriksaan': 'Q${i + 1} usia $age bln',
      'domain': 'gerak kasar',
    },
  );

  return {
    'kpsp': [
      {'usia_bulan': 6, 'pertanyaan': tenQ(6)},
      {'usia_bulan': 9, 'pertanyaan': tenQ(9)},
      {'usia_bulan': 12, 'pertanyaan': tenQ(12)},
      {'usia_bulan': 15, 'pertanyaan': tenQ(15)},
      {'usia_bulan': 18, 'pertanyaan': tenQ(18)},
      {'usia_bulan': 21, 'pertanyaan': tenQ(21)},
      {'usia_bulan': 24, 'pertanyaan': tenQ(24)},
    ],
    'intervensi_kpsp': {
      'tindakan': {
        'SESUAI': ['Teruskan pola asuh.', 'Periksa KPSP 3 bulan lagi.'],
        'MERAGUKAN': [
          'Lakukan stimulasi lebih sering.',
          'Periksa 2 minggu lagi.',
        ],
        'PENYIMPANGAN': ['Datang ke puskesmas segera.'],
      },
    },
  };
}

KpspEngine _makeEngine() {
  KpspEngine.resetInstance();
  final engine = KpspEngine.instance;
  engine.initForTesting(_buildKpspJson());
  return engine;
}

void main() {
  late KpspEngine engine;

  setUp(() => engine = _makeEngine());

  // ─── getQuestions ──────────────────────────────────────────────────────────

  group('KpspEngine.getQuestions', () {
    test('usia 6 bulan → 10 pertanyaan', () {
      expect(engine.getQuestions(6).length, equals(10));
    });

    test('usia 12 bulan (exact) → 10 pertanyaan', () {
      final q = engine.getQuestions(12);
      expect(q.length, equals(10));
      expect(q.first.no, equals(1));
    });

    test('usia 24 bulan → 10 pertanyaan', () {
      expect(engine.getQuestions(24).length, equals(10));
    });

    test('usia 13 bulan → ambil kelompok 12', () {
      final q13 = engine.getQuestions(13);
      final q12 = engine.getQuestions(12);
      expect(q13.first.question, equals(q12.first.question));
    });

    test('usia 7 bulan → ambil kelompok 6', () {
      expect(
        engine.getQuestions(7).first.question,
        equals(engine.getQuestions(6).first.question),
      );
    });

    test('usia 8 bulan → ambil kelompok 6 (< 9)', () {
      expect(
        engine.getQuestions(8).first.question,
        equals(engine.getQuestions(6).first.question),
      );
    });

    test('usia 20 bulan → ambil kelompok 18', () {
      expect(
        engine.getQuestions(20).first.question,
        equals(engine.getQuestions(18).first.question),
      );
    });

    test('usia > 24 (misal 30) → ambil kelompok 24', () {
      expect(
        engine.getQuestions(30).first.question,
        equals(engine.getQuestions(24).first.question),
      );
    });

    test('usia < 6 (misal 4) → ambil kelompok 6 (minimum)', () {
      expect(
        engine.getQuestions(4).first.question,
        equals(engine.getQuestions(6).first.question),
      );
    });

    test('belum init → kembalikan list kosong', () {
      KpspEngine.resetInstance();
      expect(KpspEngine.instance.getQuestions(12), isEmpty);
    });
  });

  // ─── getEffectiveAgeGroup ──────────────────────────────────────────────────

  group('KpspEngine.getEffectiveAgeGroup', () {
    test('6 → 6', () => expect(engine.getEffectiveAgeGroup(6), 6));
    test('7 → 6', () => expect(engine.getEffectiveAgeGroup(7), 6));
    test('9 → 9', () => expect(engine.getEffectiveAgeGroup(9), 9));
    test('10 → 9', () => expect(engine.getEffectiveAgeGroup(10), 9));
    test('12 → 12', () => expect(engine.getEffectiveAgeGroup(12), 12));
    test('24 → 24', () => expect(engine.getEffectiveAgeGroup(24), 24));
    test('25 → 24', () => expect(engine.getEffectiveAgeGroup(25), 24));
    test('4 → 6 (min)', () => expect(engine.getEffectiveAgeGroup(4), 6));
  });

  // ─── calculateScore ───────────────────────────────────────────────────────

  group('KpspEngine.calculateScore', () {
    Map<String, bool> answers(int yesCount) => {
      for (var i = 1; i <= 10; i++) 'q$i': i <= yesCount,
    };

    test(
      '10 YA → skor 10 (SESUAI)',
      () => expect(engine.calculateScore(answers(10)), 10),
    );
    test(
      '9 YA → skor 9 (SESUAI)',
      () => expect(engine.calculateScore(answers(9)), 9),
    );
    test(
      '8 YA → skor 8 (MERAGUKAN)',
      () => expect(engine.calculateScore(answers(8)), 8),
    );
    test(
      '7 YA → skor 7 (MERAGUKAN)',
      () => expect(engine.calculateScore(answers(7)), 7),
    );
    test(
      '6 YA → skor 6 (PENYIMPANGAN)',
      () => expect(engine.calculateScore(answers(6)), 6),
    );
    test(
      '0 YA → skor 0 (PENYIMPANGAN parah)',
      () => expect(engine.calculateScore(answers(0)), 0),
    );
    test('map kosong → skor 0', () => expect(engine.calculateScore({}), 0));
  });

  // ─── getIntervensiActions ─────────────────────────────────────────────────

  group('KpspEngine.getIntervensiActions', () {
    test('appropriate → aksi SESUAI', () {
      final a = engine.getIntervensiActions('appropriate');
      expect(a, isNotEmpty);
      expect(a.any((s) => s.contains('pola asuh')), isTrue);
    });

    test('doubtful → aksi MERAGUKAN', () {
      final a = engine.getIntervensiActions('doubtful');
      expect(a, isNotEmpty);
      expect(a.any((s) => s.contains('stimulasi')), isTrue);
    });

    test('deviation → aksi PENYIMPANGAN', () {
      final a = engine.getIntervensiActions('deviation');
      expect(a, isNotEmpty);
      expect(a.any((s) => s.contains('puskesmas')), isTrue);
    });

    test('kode tidak dikenal → fallback PENYIMPANGAN', () {
      final a = engine.getIntervensiActions('unknown_code');
      expect(a, isNotEmpty);
      expect(a.any((s) => s.contains('puskesmas')), isTrue);
    });
  });

  // ─── kpspAgeGroups ────────────────────────────────────────────────────────

  group('KpspEngine.kpspAgeGroups', () {
    test(
      'ada 7 kelompok usia',
      () => expect(KpspEngine.kpspAgeGroups.length, 7),
    );
    test('urutan: 6, 9, 12, 15, 18, 21, 24', () {
      expect(KpspEngine.kpspAgeGroups, equals([6, 9, 12, 15, 18, 21, 24]));
    });
  });
}
