import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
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

class _GrowthInputScreenState extends ConsumerState<GrowthInputScreen>
    with TickerProviderStateMixin {
  final _bbCtrl = TextEditingController();
  final _tbCtrl = TextEditingController();
  DateTime? _measuredDate;
  bool _isLoading = false;
  bool _guideExpanded = false;

  late final AnimationController _heroCtrl;
  late final AnimationController _sheetCtrl;
  late final AnimationController _staggerCtrl;

  late final Animation<double> _heroFade;
  late final Animation<double> _heroScale;
  late final Animation<Offset> _sheetSlide;
  late final Animation<double> _sheetFade;
  late final Animation<double> _card1Fade;
  late final Animation<double> _card2Fade;
  late final Animation<double> _card3Fade;

  // ── Palette ────────────────────────────────────────────────────────────────
  static const _deepPink = Color(0xFF7B1F4E); // dark hero bg
  static const _midPink = Color(0xFFA8355A); // hero mid
  static const _rosePrimary = Color(0xFFE8527A); // primary accent
  static const _roseSoft = Color(0xFFFFF0F4); // soft rose fill
  static const _roseLight = Color(0xFFFFD6E3); // lighter rose
  static const _mauve = Color(0xFFC2185B); // secondary accent
  static const _mauveLight = Color(0xFFFF80AB); // pill / badge accent
  static const _amber = Color(0xFFE07B39); // height accent
  static const _amberSoft = Color(0xFFFFF3EC);
  static const _gold = Color(0xFFE8C07A); // hero decoration
  static const _cream = Color(0xFFFAF8F9); // sheet bg
  static const _white = Colors.white;
  static const _textDark = Color(0xFF2A0A18);
  static const _textMed = Color(0xFF7A4560);
  static const _textLight = Color(0xFFB990A8);

  @override
  void initState() {
    super.initState();

    _heroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _sheetCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _staggerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _heroFade = CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut);
    _heroScale = Tween<double>(
      begin: 0.93,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOutCubic));

    _sheetSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOutQuart));
    _sheetFade = CurvedAnimation(parent: _sheetCtrl, curve: Curves.easeOut);

    _card1Fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _staggerCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );
    _card2Fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _staggerCtrl,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
      ),
    );
    _card3Fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _staggerCtrl,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
      ),
    );

    _heroCtrl.forward().then(
      (_) => _sheetCtrl.forward().then((_) => _staggerCtrl.forward()),
    );
  }

  @override
  void dispose() {
    _bbCtrl.dispose();
    _tbCtrl.dispose();
    _heroCtrl.dispose();
    _sheetCtrl.dispose();
    _staggerCtrl.dispose();
    super.dispose();
  }

  // ── Submit ─────────────────────────────────────────────────────────────────
  Future<void> _submit(dynamic child, String parentUid) async {
    if (_measuredDate != null && _measuredDate!.isAfter(DevTimeManager.instance.now)) {
      _showSnack('Tanggal tidak boleh di masa depan', isError: true);
      return;
    }
    if (_bbCtrl.text.isEmpty || _tbCtrl.text.isEmpty) {
      _showSnack('Lengkapi data berat dan tinggi badan', isError: true);
      return;
    }
    final weightKg = double.tryParse(_bbCtrl.text);
    final heightCm = double.tryParse(_tbCtrl.text);
    if (weightKg == null || heightCm == null) {
      _showSnack('Format angka tidak valid', isError: true);
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    final docId = await ref
        .read(growthNotifierProvider.notifier)
        .saveRecord(
          parentUid: parentUid,
          child: child,
          weightKg: weightKg,
          heightCm: heightCm,
          headCircCm: null,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (docId != null) {
      // Tampilkan notifikasi sukses dengan animasi
      _showSuccessAnimation(
        title: 'Data Tersimpan!',
        message: 'Data pertumbuhan si kecil berhasil disimpan.',
        icon: Icons.check_circle_rounded,
        childId: child.id,
      );
    } else {
      final error = ref.read(growthNotifierProvider);
      _showSnack(
        error.hasError ? error.error.toString() : 'Gagal menyimpan data',
        isError: true,
      );
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.info_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: _white,
              size: 17,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                msg,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? _deepPink : _rosePrimary,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 8,
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final selectedChild = ref.watch(selectedChildProvider);

    if (selectedChild == null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(Routes.dashboard);
          }
        },
      );
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final parentUid = authState.value?.uid ?? '';
    if (parentUid.isEmpty) {
      return _errorScaffold(
        message: 'Sesi Berakhir',
        onAction: () => context.go(Routes.login),
        actionLabel: 'Login Kembali',
      );
    }

    final childDetailAsync = ref.watch(childDetailProvider(selectedChild));
    return childDetailAsync.when(
      loading: () => _buildSkeleton(),
      error:
          (e, _) => Scaffold(
            backgroundColor: _cream,
            appBar: _appBar(),
            body: _errorBody(
              message: 'Gagal Memuat Data',
              subtitle: e.toString(),
              onAction: () => ref.refresh(childDetailProvider(selectedChild)),
              actionLabel: 'Coba Lagi',
            ),
          ),
      data: (child) {
        if (child == null) {
          return _errorScaffold(
            message: 'Data Anak Tidak Ditemukan',
            onAction: () => context.go(Routes.dashboard),
            actionLabel: 'Ke Dashboard',
          );
        }
        final normalRange = ref.watch(
          normalRangeProvider((
            ageMonths: child.ageMonths,
            gender: child.gender,
          )),
        );
        return _buildMain(child, normalRange, parentUid);
      },
    );
  }

  // ── Main scaffold ──────────────────────────────────────────────────────────
  Widget _buildMain(dynamic child, dynamic normalRange, String parentUid) {
    return Scaffold(
      backgroundColor: _deepPink,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Hero App Bar ────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            stretch: true,
            backgroundColor: _deepPink,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _white.withOpacity(0.15),
                  border: Border.all(color: _white.withOpacity(0.22)),
                ),
                child: const Icon(Icons.arrow_back_rounded, color: _white, size: 20),
              ),
            ),
            title: const Text(
              'Input Pertumbuhan',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _white,
                letterSpacing: 0.8,
              ),
            ),
            centerTitle: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF5C1035), _deepPink, Color(0xFF9C2D58)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 50, 24, 0),
                    child: _heroZone(child),
                  ),
                ),
              ),
            ),
          ),
          // ── Form Content ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _formSheet(child, normalRange, parentUid),
          ),
        ],
      ),
    );
  }

  // ── Hero Background ────────────────────────────────────────────────────────
  Widget _heroBg() {
    return Stack(
      children: [
        // Main pink gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF5C1035), _deepPink, Color(0xFF9C2D58)],
            ),
          ),
        ),
        // Soft radial glow — rose top right
        Positioned(
          top: -60,
          right: -60,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [_rosePrimary.withOpacity(0.25), Colors.transparent],
              ),
            ),
          ),
        ),
        // Gold glow bottom left
        Positioned(
          bottom: MediaQuery.of(context).size.height * 0.42,
          left: -40,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [_gold.withOpacity(0.15), Colors.transparent],
              ),
            ),
          ),
        ),
        // Dot accents
        ...List.generate(5, (i) {
          final offsets = [
            const Offset(50, 40),
            const Offset(150, 20),
            const Offset(260, 70),
            const Offset(320, 30),
            const Offset(80, 120),
          ];
          return Positioned(
            left: offsets[i].dx,
            top: offsets[i].dy,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _white.withOpacity(0.18),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _white.withOpacity(0.15),
            border: Border.all(color: _white.withOpacity(0.22)),
          ),
          child: const Icon(Icons.arrow_back_rounded, color: _white, size: 20),
        ),
      ),
      title: const Text(
        'Input Pertumbuhan',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: _white,
          letterSpacing: 0.8,
        ),
      ),
      centerTitle: true,
    );
  }

  // ── Hero Zone ──────────────────────────────────────────────────────────────
  Widget _heroZone(dynamic child) {
    final latestGrowthAsync = ref.watch(latestGrowthProvider(child.id));
    String lastMeasured = 'Belum ada data';
    latestGrowthAsync.whenData((growth) {
      if (growth != null) {
        final diff = DevTimeManager.instance.now.difference(growth.measuredAt);
        if (diff.inDays == 0)
          lastMeasured = 'Hari ini';
        else if (diff.inDays == 1)
          lastMeasured = 'Kemarin';
        else if (diff.inDays < 7)
          lastMeasured = '${diff.inDays} hari lalu';
        else if (diff.inDays < 30)
          lastMeasured = '${(diff.inDays / 7).floor()} minggu lalu';
        else
          lastMeasured = '${(diff.inDays / 30).floor()} bulan lalu';
      }
    });

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Gold accent line
          Container(
            width: 36,
            height: 3,
            decoration: BoxDecoration(
              color: _gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pantau Tumbuh\nKembang si Kecil',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _white,
              height: 1.18,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _heroPill(
                Icons.child_care_rounded,
                'Usia ${child.ageMonths} bln',
                _mauveLight,
              ),
              const SizedBox(width: 8),
              _heroPill(Icons.update_rounded, lastMeasured, _gold),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroPill(IconData icon, String label, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: accent),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  // ── Form Sheet ─────────────────────────────────────────────────────────────
  Widget _formSheet(dynamic child, dynamic normalRange, String parentUid) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(36),
          topRight: Radius.circular(36),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (DevTimeManager.instance.isDevModeEnabled) ...[
              _devBanner(),
              const SizedBox(height: 12),
            ],

            FadeTransition(
              opacity: _card1Fade,
              child: _buildSectionLabel('📅  Tanggal Pengukuran'),
            ),
            const SizedBox(height: 12),
            FadeTransition(
              opacity: _card1Fade,
              child: _buildDateSelector(),
            ),
            const SizedBox(height: 20),
            FadeTransition(
              opacity: _card1Fade,
              child: _buildSectionLabel('📐  Data Pengukuran'),
            ),
            const SizedBox(height: 12),

            // Weight
            FadeTransition(
              opacity: _card1Fade,
              child: _CleanInputCard(
                controller: _bbCtrl,
                label: 'Berat Badan',
                unit: 'kg',
                icon: Icons.monitor_weight_outlined,
                accentColor: _rosePrimary,
                iconBgColor: _roseSoft,
                description: 'Timbang saat perut kosong',
              ),
            ),
            const SizedBox(height: 12),

            // Height
            FadeTransition(
              opacity: _card2Fade,
              child: _CleanInputCard(
                controller: _tbCtrl,
                label: 'Tinggi Badan',
                unit: 'cm',
                icon: Icons.straighten_rounded,
                accentColor: _amber,
                iconBgColor: _amberSoft,
                description: 'Ukur saat posisi berbaring',
              ),
            ),
            const SizedBox(height: 20),

            FadeTransition(
              opacity: _card2Fade,
              child: _buildReferenceCard(child, normalRange),
            ),
            const SizedBox(height: 16),

            FadeTransition(
              opacity: _card3Fade,
              child: _buildGuideAccordion(),
            ),
            const SizedBox(height: 24),

            FadeTransition(
              opacity: _card3Fade,
              child: _buildCTA(child, parentUid),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section Label ──────────────────────────────────────────────────────────
  Widget _buildSectionLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13.5,
      fontWeight: FontWeight.w700,
      color: _textDark,
      letterSpacing: -0.2,
    ),
  );

  // ── Date Selector ──────────────────────────────────────────────────────────
  Widget _buildDateSelector() {
    final now = DevTimeManager.instance.now;
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _measuredDate ?? now,
          firstDate: now.subtract(const Duration(days: 365)),
          lastDate: now,
          helpText: 'Pilih tanggal pengukuran',
        );
        if (picked != null) {
          setState(() => _measuredDate = picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _rosePrimary.withOpacity(0.18)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _roseSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.calendar_today_rounded, color: _rosePrimary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tanggal Pengukuran',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _textMed,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _measuredDate != null
                        ? DateFormat('dd MMMM yyyy', 'id_ID').format(_measuredDate!)
                        : 'Pilih tanggal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_drop_down, color: _rosePrimary, size: 26),
          ],
        ),
      ),
    );
  }

  // ── Reference Card ─────────────────────────────────────────────────────────
  Widget _buildReferenceCard(dynamic child, dynamic normalRange) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _rosePrimary.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: _rosePrimary.withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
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
                  gradient: LinearGradient(
                    colors: [_midPink.withOpacity(0.85), _deepPink],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: _white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Referensi Normal WHO',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  Text(
                    '${child.gender == 'L' ? 'Laki-laki' : 'Perempuan'} • ${child.ageMonths} bulan',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: _textLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (normalRange != null) ...[
            _refRow(
              'Berat Badan',
              '${normalRange.minWeight.toStringAsFixed(1)} – ${normalRange.maxWeight.toStringAsFixed(1)} kg',
              Icons.monitor_weight_outlined,
              _rosePrimary,
              _roseSoft,
            ),
            const SizedBox(height: 8),
            _refRow(
              'Tinggi Badan',
              '${normalRange.minHeight.toStringAsFixed(1)} – ${normalRange.maxHeight.toStringAsFixed(1)} cm',
              Icons.straighten_rounded,
              _amber,
              _amberSoft,
            ),
          ] else
            const Text(
              'Data referensi tidak tersedia',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: _textLight,
              ),
            ),
        ],
      ),
    );
  }

  Widget _refRow(
    String label,
    String value,
    IconData icon,
    Color color,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5,
              color: _textMed,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── Guide Accordion ────────────────────────────────────────────────────────
  Widget _buildGuideAccordion() {
    return Container(
      decoration: BoxDecoration(
        color: _white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEEE0E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _guideExpanded = !_guideExpanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _gold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text('💡', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Panduan Pengukuran',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: _guideExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: _roseSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _rosePrimary,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOut,
            child:
                _guideExpanded
                    ? Column(
                      children: [
                        Divider(
                          color: Colors.grey.withOpacity(0.12),
                          height: 1,
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                          child: Column(
                            children: [
                              _guideStep(
                                '⚖️',
                                'Menimbang Berat Badan',
                                _rosePrimary,
                                'Pastikan timbangan di permukaan datar. Lepaskan pakaian tebal atau popok yang penuh.',
                              ),
                              const SizedBox(height: 10),
                              _guideStep(
                                '📏',
                                'Mengukur Tinggi Badan',
                                _amber,
                                'Baringkan anak (usia < 2 tahun). Pastikan kepala menempel papan dan lutut lurus.',
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _guideStep(String emoji, String title, Color color, String desc) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 17)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: _textMed,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── CTA Button ─────────────────────────────────────────────────────────────
  Widget _buildCTA(dynamic child, String parentUid) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 58,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_deepPink, _rosePrimary],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: _rosePrimary.withOpacity(0.40),
                  blurRadius: 20,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : () => _submit(child, parentUid),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: _white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child:
                  _isLoading
                      ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: _white,
                          strokeWidth: 2.5,
                        ),
                      )
                      : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.save_rounded, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Simpan & Kembali',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.1,
                              ),
                            ),
                          ],
                        ),
                      ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Dev Banner ─────────────────────────────────────────────────────────────
  Widget _devBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF90CAF9)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.developer_mode_rounded,
            color: Color(0xFF1976D2),
            size: 18,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Developer Mode Aktif',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1976D2),
                ),
              ),
              Text(
                'Tanggal: ${DevTimeManager.instance.displayDate} '
                '(${DevTimeManager.instance.timeOffsetDays > 0 ? '+' : ''}'
                '${DevTimeManager.instance.timeOffsetDays} hari)',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: Color(0xFF1976D2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Skeleton ───────────────────────────────────────────────────────────────
  Widget _buildSkeleton() {
    return Scaffold(
      backgroundColor: _deepPink,
      appBar: _appBar(),
      body: Container(
        margin: const EdgeInsets.only(top: 120),
        decoration: const BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(36),
            topRight: Radius.circular(36),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            children: const [
              SkeletonCard(height: 130),
              SizedBox(height: 16),
              SkeletonCard(height: 130),
              SizedBox(height: 16),
              SkeletonCard(height: 110),
              SizedBox(height: 16),
              SkeletonCard(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  // ── Error helpers ──────────────────────────────────────────────────────────
  Widget _errorScaffold({
    required String message,
    required VoidCallback onAction,
    required String actionLabel,
  }) {
    return Scaffold(
      backgroundColor: _cream,
      body: _errorBody(
        message: message,
        onAction: onAction,
        actionLabel: actionLabel,
      ),
    );
  }

  Widget _errorBody({
    required String message,
    String? subtitle,
    required VoidCallback onAction,
    required String actionLabel,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _rosePrimary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 36,
                color: _rosePrimary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _textDark,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: _textMed,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: _rosePrimary,
                foregroundColor: _white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 13,
                ),
              ),
              child: Text(
                actionLabel,
                style: const TextStyle(fontFamily: 'Poppins'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Success Animation ──────────────────────────────────────────────────────
  void _showSuccessAnimation({
    required String title,
    required String message,
    required IconData icon,
    required String childId,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => _GrowthSuccessPopup(
        title: title,
        message: message,
        icon: icon,
        onDismiss: () {
          Navigator.pop(ctx);
          context.go('/child/$childId', extra: {
            'title': 'Data Tersimpan!',
            'message': 'Data pertumbuhan si kecil berhasil disimpan.',
            'icon': Icons.check_circle_rounded,
          });
        },
      ),
    );
  }
}

// ── Success Popup Animation ─────────────────────────────────────────────────
class _GrowthSuccessPopup extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final VoidCallback onDismiss;

  const _GrowthSuccessPopup({
    required this.title,
    required this.message,
    required this.icon,
    required this.onDismiss,
  });

  @override
  State<_GrowthSuccessPopup> createState() => _GrowthSuccessPopupState();
}

class _GrowthSuccessPopupState extends State<_GrowthSuccessPopup>
    with SingleTickerProviderStateMixin {
  static const _rosePrimary = Color(0xFFE8527A);
  static const _roseSoft = Color(0xFFFFF0F4);
  static const _textDark = Color(0xFF2A0A18);
  static const _textMed = Color(0xFF7A4560);

  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _checkAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    _checkAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: _rosePrimary.withValues(alpha: 0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _checkAnim,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          _rosePrimary,
                          _rosePrimary.withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _rosePrimary.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.icon,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.message,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: _textMed,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AnimatedBuilder(
                  animation: _checkAnim,
                  builder: (context, child) {
                    return LinearProgressIndicator(
                      value: _checkAnim.value,
                      backgroundColor: _roseSoft,
                      valueColor: const AlwaysStoppedAnimation<Color>(_rosePrimary),
                      borderRadius: BorderRadius.circular(4),
                    );
                  },
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: widget.onDismiss,
                  child: Text(
                    'Kembali ke Dashboard',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _rosePrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Clean Input Card — putih/transparan, border tipis, angka besar
// ══════════════════════════════════════════════════════════════════════════════
class _CleanInputCard extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final IconData icon;
  final Color accentColor;
  final Color iconBgColor;
  final String description;

  const _CleanInputCard({
    required this.controller,
    required this.label,
    required this.unit,
    required this.icon,
    required this.accentColor,
    required this.iconBgColor,
    required this.description,
  });

  @override
  State<_CleanInputCard> createState() => _CleanInputCardState();
}

class _CleanInputCardState extends State<_CleanInputCard> {
  bool _focused = false;

  static const _white = Colors.white;
  static const _textDark = Color(0xFF2A0A18);
  static const _textLight = Color(0xFFB990A8);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: _focused ? _white : _white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _focused
              ? widget.accentColor.withOpacity(0.65)
              : const Color(0xFFE8D8E2),
          width: _focused ? 1.5 : 1.0,
        ),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: widget.accentColor.withOpacity(0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // ── Icon ──────────────────────────────────────────────────
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: widget.iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(widget.icon, color: widget.accentColor, size: 20),
            ),
            const SizedBox(width: 12),
            
            // ── Label & Desc ──────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.description,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: _textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // ── Input Field ───────────────────────────────────────────
            Container(
              width: 100,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: widget.accentColor.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _focused ? widget.accentColor.withOpacity(0.4) : Colors.transparent,
                ),
              ),
              child: Focus(
                onFocusChange: (f) => setState(() => _focused = f),
                child: TextField(
                  controller: widget.controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: widget.accentColor,
                  ),
                  decoration: InputDecoration(
                    hintText: '0.0',
                    hintStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: widget.accentColor.withOpacity(0.3),
                    ),
                    suffixText: ' ${widget.unit}',
                    suffixStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: widget.accentColor.withOpacity(0.7),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
