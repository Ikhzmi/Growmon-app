import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/dev_time_manager.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart'
    hide normalRangeProvider;
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../providers/growth_provider.dart';

class GrowthInputScreen extends ConsumerStatefulWidget {
  const GrowthInputScreen({super.key});
  @override
  ConsumerState<GrowthInputScreen> createState() => _GrowthInputScreenState();
}

class _GrowthInputScreenState extends ConsumerState<GrowthInputScreen> {
  final _bbCtrl = TextEditingController();
  final _tbCtrl = TextEditingController();
  bool _isLoading = false;
  bool _guideExpanded = false;

  @override
  void dispose() {
    _bbCtrl.dispose();
    _tbCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(dynamic child, String parentUid) async {
    // Validasi input
    if (_bbCtrl.text.isEmpty || _tbCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lengkapi data berat dan tinggi badan'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    final weightKg = double.tryParse(_bbCtrl.text);
    final heightCm = double.tryParse(_tbCtrl.text);

    if (weightKg == null || heightCm == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Format angka tidak valid'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    // ✅ Simpan ke Firestore via provider Dev A
    final docId = await ref
        .read(growthNotifierProvider.notifier)
        .saveRecord(
          parentUid: parentUid,
          child: child,
          weightKg: weightKg,
          heightCm: heightCm,
          headCircCm: null, // Lingkar kepala tidak digunakan
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (docId != null) {
      // Berhasil
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                'Data pertumbuhan berhasil disimpan!',
                style: AppTypography.bodyMedium.copyWith(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: AppColors.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );

      // Navigate ke result screen
      context.push(Routes.result);
    } else {
      // Gagal
      final error = ref.read(growthNotifierProvider);
      final errorMsg =
          error.hasError ? error.error.toString() : 'Gagal menyimpan data';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Watch providers dari Dev A
    final authState = ref.watch(authStateProvider);
    final selectedChild = ref.watch(selectedChildProvider);

    // Jika belum ada anak yang dipilih, redirect ke dashboard
    if (selectedChild == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(Routes.dashboard);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final parentUid = authState.value?.uid ?? '';
    if (parentUid.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              const Text('Sesi Berakhir'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => context.go(Routes.login),
                child: const Text('Login Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    // Watch child detail untuk data lengkap
    final childDetailAsync = ref.watch(childDetailProvider(selectedChild));

    return childDetailAsync.when(
      loading: () => _buildLoadingSkeleton(),
      error:
          (error, stack) => Scaffold(
            backgroundColor: AppColors.background,
            appBar: _buildAppBar(context),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  const Text('Gagal Memuat Data Anak'),
                  const SizedBox(height: 8),
                  Text(error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed:
                        () => ref.refresh(childDetailProvider(selectedChild)),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
      data: (child) {
        if (child == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  const Text('Data Anak Tidak Ditemukan'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.go(Routes.dashboard),
                    child: const Text('Kembali ke Dashboard'),
                  ),
                ],
              ),
            ),
          );
        }

        // Watch normal range untuk referensi
        final normalRange = ref.watch(
          normalRangeProvider((
            ageMonths: child.ageMonths,
            gender: child.gender,
          )),
        );

        return _buildContent(context, child, normalRange, parentUid);
      },
    );
  }

  // ── Build Loading Skeleton ────────────────────────────────────────────────────
  Widget _buildLoadingSkeleton() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          children: const [
            SkeletonCard(height: 160),
            SizedBox(height: AppSpacing.xl),
            SkeletonCard(height: 120),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: SkeletonCard(height: 120)),
                SizedBox(width: AppSpacing.md),
                Expanded(child: SkeletonCard(height: 120)),
              ],
            ),
            SizedBox(height: AppSpacing.xl),
            SkeletonCard(height: 180),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.grafik),
    );
  }

  // ── Build Content ─────────────────────────────────────────────────────────────
  Widget _buildContent(
    BuildContext context,
    dynamic child,
    dynamic normalRange,
    String parentUid,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Dev Mode Banner ─────────────────────────────────────────────
            if (DevTimeManager.instance.isDevModeEnabled) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: const Color(0xFF1976D2)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.developer_mode_rounded,
                      color: Color(0xFF1976D2),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Developer Mode Aktif',
                            style: AppTypography.labelMedium.copyWith(
                              color: const Color(0xFF1976D2),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Tanggal: ${DevTimeManager.instance.displayDate} (${DevTimeManager.instance.timeOffsetDays > 0 ? '+' : ''}${DevTimeManager.instance.timeOffsetDays} hari)',
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFF1976D2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            // ── Hero Card ───────────────────────────────────────────────────
            _buildHeroCard(child),
            const SizedBox(height: AppSpacing.xl),

            // ── Bento Input Grid ────────────────────────────────────────────
            _buildInputGrid(),
            const SizedBox(height: AppSpacing.xl),

            // ── Reference Card ──────────────────────────────────────────────
            _buildReferenceCard(child, normalRange),
            const SizedBox(height: AppSpacing.xl),

            // ── Guide Accordion ─────────────────────────────────────────────
            _buildGuideAccordion(),
            const SizedBox(height: AppSpacing.xxl),

            // ── CTA Button ──────────────────────────────────────────────────
            _buildCTAButton(child, parentUid),
            const SizedBox(height: AppSpacing.huge),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.grafik),
    );
  }

  // ── Build AppBar ──────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: const Color(0x1AF06292),
      surfaceTintColor: Colors.white,
      leading: IconButton(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
      ),
      title: Text(
        'Input Pertumbuhan',
        style: AppTypography.headlineMedium.copyWith(
          color: const Color(0xFF9C2752),
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => context.push(Routes.growthChart),
          icon: const Icon(Icons.history_rounded, color: AppColors.primary),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFFCE4EC)),
      ),
    );
  }

  // ── Hero Card ─────────────────────────────────────────────────────────────────
  Widget _buildHeroCard(dynamic child) {
    // Get last measured date from latest growth record
    final latestGrowthAsync = ref.watch(latestGrowthProvider(child.id));
    String lastMeasured = 'Belum ada data';

    latestGrowthAsync.whenData((growth) {
      if (growth != null) {
        final now = DevTimeManager.instance.now; // ✅ Gunakan DevTimeManager
        final diff = now.difference(growth.measuredAt);
        if (diff.inDays == 0) {
          lastMeasured = 'Hari ini';
        } else if (diff.inDays == 1) {
          lastMeasured = 'Kemarin';
        } else if (diff.inDays < 7) {
          lastMeasured = '${diff.inDays} hari lalu';
        } else if (diff.inDays < 30) {
          lastMeasured = '${(diff.inDays / 7).floor()} minggu lalu';
        } else {
          lastMeasured = '${(diff.inDays / 30).floor()} bulan lalu';
        }
      }
    });
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFCE4EC), Color(0xFFF48FB1)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1AAD2B57),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative icon
          Positioned(
            right: -8,
            bottom: -8,
            child: Opacity(
              opacity: 0.1,
              child: const Icon(
                Icons.show_chart_rounded,
                size: 100,
                color: Color(0xFFAD2B57),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data Terakhir: $lastMeasured',
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Mari pantau tumbuh\nkembang si Kecil',
                style: AppTypography.headlineLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_formatDate(DateTime.now())} • Usia saat ini: ${child.ageMonths} bulan',
                      style: AppTypography.labelMedium.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Bento Input Grid ──────────────────────────────────────────────────────────
  Widget _buildInputGrid() {
    return Column(
      children: [
        // BB — full width
        _InputCard(
          controller: _bbCtrl,
          label: 'Berat Badan',
          unit: 'kg',
          icon: Icons.monitor_weight_outlined,
          iconBgColor: const Color(0x1AAD2B57),
          iconColor: AppColors.primary,
          valueColor: AppColors.primary,
          unitHintColor: const Color(0xFFF48FB1),
          fullWidth: true,
        ),
        const SizedBox(height: AppSpacing.md),
        // TB + LK — 2 kolom
        Row(
          children: [
            Expanded(
              child: _InputCard(
                controller: _tbCtrl,
                label: 'Tinggi',
                unit: 'cm',
                icon: Icons.straighten_rounded,
                iconBgColor: const Color(0x1A06D6A0),
                iconColor: AppColors.secondary,
                valueColor: AppColors.secondary,
                unitHintColor: const Color(0x6606D6A0),
                fullWidth: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // ── Reference Card ────────────────────────────────────────────────────────────
  Widget _buildReferenceCard(dynamic child, dynamic normalRange) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.accentContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: const Color(0xFFF48FB1).withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Referensi Nilai Normal',
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Berdasarkan standar WHO untuk anak ${child.gender == 'L' ? 'laki-laki' : 'perempuan'} usia ${child.ageMonths} bulan:',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (normalRange != null) ...[
            _refRow(
              'Berat Badan',
              '${normalRange.minWeight.toStringAsFixed(1)} – ${normalRange.maxWeight.toStringAsFixed(1)} kg',
            ),
            const SizedBox(height: AppSpacing.sm),
            _refRow(
              'Tinggi Badan',
              '${normalRange.minHeight.toStringAsFixed(1)} – ${normalRange.maxHeight.toStringAsFixed(1)} cm',
            ),
          ] else ...[
            const Text(
              'Data referensi tidak tersedia',
              style: TextStyle(color: AppColors.textHint),
            ),
          ],
        ],
      ),
    );
  }

  Widget _refRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTypography.headlineSmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Guide Accordion ───────────────────────────────────────────────────────────
  Widget _buildGuideAccordion() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _guideExpanded = !_guideExpanded),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'Panduan Pengukuran',
                    style: AppTypography.headlineSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _guideExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.expand_more_rounded,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child:
                _guideExpanded
                    ? Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        0,
                        AppSpacing.xl,
                        AppSpacing.xl,
                      ),
                      child: Column(
                        children: [
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: AppSpacing.lg),
                          _guideStep(
                            number: '1',
                            color: AppColors.primary,
                            title: 'Menimbang Berat',
                            desc:
                                'Pastikan timbangan di permukaan datar. Lepaskan pakaian tebal atau popok yang penuh.',
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _guideStep(
                            number: '2',
                            color: AppColors.info,
                            title: 'Mengukur Tinggi',
                            desc:
                                'Baringkan anak (untuk < 2th). Pastikan kepala menempel dan lutut lurus.',
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _guideStep({
    required String number,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Center(
            child: Text(
              number,
              style: AppTypography.labelLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.headlineSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                desc,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── CTA Button ────────────────────────────────────────────────────────────────
  Widget _buildCTAButton(dynamic child, String parentUid) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 64,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () => _submit(child, parentUid),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 6,
              shadowColor: const Color(0x4DAD2B57),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
            ),
            child:
                _isLoading
                    ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.analytics_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          'Analisis Data',
                          style: AppTypography.headlineMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Data akan dianalisis menggunakan standar deviasi WHO (Z-Score)',
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textHint,
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ── Input Card ────────────────────────────────────────────────────────────────
class _InputCard extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final Color valueColor;
  final Color unitHintColor;
  final bool fullWidth;

  const _InputCard({
    required this.controller,
    required this.label,
    required this.unit,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.valueColor,
    required this.unitHintColor,
    required this.fullWidth,
  });

  @override
  State<_InputCard> createState() => _InputCardState();
}

class _InputCardState extends State<_InputCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: _focused ? widget.iconColor : AppColors.border,
          width: _focused ? 1.5 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: widget.iconBgColor,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(widget.icon, color: widget.iconColor, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                widget.label,
                style: AppTypography.headlineSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Focus(
            onFocusChange: (f) => setState(() => _focused = f),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                TextField(
                  controller: widget.controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  style: (widget.fullWidth
                          ? AppTypography.displayMedium
                          : AppTypography.headlineLarge)
                      .copyWith(
                        color: widget.valueColor,
                        fontWeight: FontWeight.w700,
                      ),
                  decoration: InputDecoration(
                    hintText: '0.0',
                    hintStyle: (widget.fullWidth
                            ? AppTypography.displayMedium
                            : AppTypography.headlineLarge)
                        .copyWith(color: widget.unitHintColor),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xl,
                      horizontal: AppSpacing.xl,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xl),
                  child: Text(
                    widget.unit,
                    style: (widget.fullWidth
                            ? AppTypography.displayMedium
                            : AppTypography.headlineMedium)
                        .copyWith(color: widget.unitHintColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
