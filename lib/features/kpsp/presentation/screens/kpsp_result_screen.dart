import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/growmon_data_engine.dart';
import '../../../../shared/models/kpsp_result_model.dart';
import '../../../../core/constants/route_names.dart';

class KpspResultScreen extends ConsumerWidget {
  final String childId;
  final KpspResultModel result;

  const KpspResultScreen({
    super.key,
    required this.childId,
    required this.result,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.childDashboard(childId)),
        ),
        title: Text(
          'Hasil KPSP',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildResultCard(context),
            const SizedBox(height: 20),
            _buildIntervensiCard(context),
            const SizedBox(height: 24),
            _buildCTAButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context) {
    final colors = _getKpspColors(result.interpretation);
    final icon = _getKpspIcon(result.interpretation);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.$1, colors.$1.withValues(alpha: 0.85)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.$1.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            DateFormat('dd MMM yyyy').format(result.evaluatedAt),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${result.score}',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: colors.$1,
                              ),
                            ),
                            Text(
                              '/10',
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.$1.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(icon, color: Colors.white, size: 28),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  result.interpretation.label,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _getKpspDescription(result.interpretation),
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.9),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntervensiCard(BuildContext context) {
    final items = _getIntervensiItems(result.interpretation);
    final colors = _getKpspColors(result.interpretation);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.$2,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.$1.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.medical_services_rounded, color: colors.$1, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Intervensi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A1F2E),
                        ),
                      ),
                      Text(
                        'Langkah yang perlu dilakukan',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: items.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: colors.$2,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${entry.key + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.$1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF4B5563),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCTAButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () => context.go(Routes.childDashboard(childId)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.arrow_back_ios_new_rounded, size: 16),
            SizedBox(width: 8),
            Text(
              'Kembali ke Dashboard',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getKpspDescription(KpspInterpretation interp) {
    return switch (interp) {
      KpspInterpretation.appropriate => 'Perkembangan anak sesuai dengan usianya.',
      KpspInterpretation.doubtful => 'Perkembangan anak perlu diperhatikan.',
      KpspInterpretation.deviation => 'Perkembangan anak memerlukan konsultasi dokter.',
    };
  }

  (Color, Color) _getKpspColors(KpspInterpretation interp) {
    return switch (interp) {
      KpspInterpretation.appropriate => (const Color(0xFF22836A), const Color(0xFFECFDF5)),
      KpspInterpretation.doubtful => (const Color(0xFFD97706), const Color(0xFFFFFBEB)),
      KpspInterpretation.deviation => (const Color(0xFFDC2626), const Color(0xFFFEE2E2)),
    };
  }

  IconData _getKpspIcon(KpspInterpretation interp) {
    return switch (interp) {
      KpspInterpretation.appropriate => Icons.check_circle_rounded,
      KpspInterpretation.doubtful => Icons.help_rounded,
      KpspInterpretation.deviation => Icons.warning_rounded,
    };
  }

  List<String> _getIntervensiItems(KpspInterpretation interp) {
    final key = switch (interp) {
      KpspInterpretation.appropriate => 'sesuai',
      KpspInterpretation.doubtful => 'meragukan',
      KpspInterpretation.deviation => 'penyimpangan',
    };

    final items = GrowmonDataEngine.instance.getKpspIntervensi(key);
    if (items.isNotEmpty) return items;

    return switch (interp) {
      KpspInterpretation.appropriate => [
        'Terima kasih telah mengasuh anak dengan baik.',
        'Teruskan pola asuh sesuai tahapan perkembangan.',
        'Lakukan stimulasi perkembangan anak setiap saat sesuai usia.',
        'Jadwalkan pemeriksaan KPSP pada usia 3 bulan berikutnya.',
      ],
      KpspInterpretation.doubtful => [
        'Tingkatkan stimulasi perkembangan anak lebih sering setiap saat.',
        'Lakukan stimulasi secara berkelanjutan untuk mengejar keterlambatan.',
        'Bawa anak ke puskesmas untuk mendeteksi penyakit yang menyebabkan keterlambatan.',
        'Periksa perkembangan anak kembali dalam 2 minggu.',
      ],
      KpspInterpretation.deviation => [
        'Datang ke puskesmas atau rumah sakit untuk pemeriksaan menyeluruh.',
        'Lakukan anamnesis, pemeriksaan fisik umum, dan neurologis.',
        'Pemeriksaan penunjang akan dilakukan bila ada indikasi.',
        'Segera konsultasikan dengan dokter spesialis anak.',
      ],
    };
  }
}
