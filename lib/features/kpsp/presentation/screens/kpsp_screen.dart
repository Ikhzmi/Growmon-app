import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

const _kpspQuestions = [
  (
    q: 'Apakah bayi dapat duduk sendiri tanpa bantuan?',
    hint: 'Pastikan tidak ada benda yang menopang bayi saat mencoba duduk.',
  ),
  (
    q: 'Apakah bayi dapat mengucapkan "mama" atau "papa" walau belum tepat?',
    hint: 'Perhatikan apakah bayi mengeluarkan suara yang menyerupai kata.',
  ),
  (
    q: 'Apakah bayi memegang mainan dengan dua tangan?',
    hint: 'Berikan mainan kecil dan amati cara bayi memegangnya.',
  ),
  (
    q: 'Apakah bayi merespons saat dipanggil namanya?',
    hint: 'Panggil nama bayi dari jarak sekitar 1 meter tanpa gerakan.',
  ),
  (
    q: 'Apakah bayi dapat berdiri dengan berpegangan selama beberapa detik?',
    hint: 'Bantu bayi berdiri lalu lepaskan perlahan.',
  ),
  (
    q: 'Apakah bayi menjangkau dan mengambil mainan kecil?',
    hint: 'Letakkan mainan sedikit di luar jangkauan dan amati reaksinya.',
  ),
  (
    q: 'Apakah bayi memindahkan mainan dari satu tangan ke tangan lain?',
    hint: 'Berikan mainan di satu tangan dan amati apakah berpindah.',
  ),
  (
    q: 'Apakah bayi merespons cermin dengan senyuman atau vokalisasi?',
    hint: 'Tunjukkan cermin dan amati ekspresi serta suara bayi.',
  ),
  (
    q: 'Apakah bayi dapat berdiri sendiri selama 2 detik?',
    hint:
        'Pastikan anak tidak berpegangan pada benda apapun saat mencoba berdiri.',
  ),
  (
    q: 'Apakah bayi bermain cilukba/petak umpet?',
    hint: 'Sembunyikan wajah lalu muncul kembali, amati reaksi bayi.',
  ),
];

class KpspScreen extends StatefulWidget {
  const KpspScreen({super.key});
  @override
  State<KpspScreen> createState() => _KpspScreenState();
}

class _KpspScreenState extends State<KpspScreen>
    with SingleTickerProviderStateMixin {
  int _current = 0;
  final Map<int, bool> _answers = {};
  bool _isSubmitting = false;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  // Placeholder — akan dari provider
  final int _childAgeMonths = 12;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.08, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _fadeAnim = CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut);
    _slideCtrl.forward();
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  void _answer(bool val) {
    HapticFeedback.lightImpact();
    setState(() => _answers[_current] = val);
    if (_current < _kpspQuestions.length - 1) {
      Future.delayed(const Duration(milliseconds: 300), _next);
    }
  }

  void _next() {
    if (_current < _kpspQuestions.length - 1) {
      _slideCtrl.reset();
      setState(() => _current++);
      _slideCtrl.forward();
    }
  }

  void _prev() {
    if (_current > 0) {
      _slideCtrl.reset();
      setState(() => _current--);
      _slideCtrl.forward();
    }
  }

  Future<void> _submit() async {
    HapticFeedback.mediumImpact();
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    _showResult(_answers.values.where((v) => v).length);
  }

  void _showResult(int score) {
    String label;
    Color color;
    String emoji;
    String desc;
    if (score >= 9) {
      label = 'Sesuai Usia';
      color = AppColors.success;
      emoji = '🎉';
      desc =
          'Perkembangan anak sesuai dengan usianya. Terus berikan stimulasi yang tepat!';
    } else if (score >= 7) {
      label = 'Meragukan';
      color = AppColors.warning;
      emoji = '⚠️';
      desc =
          'Ada beberapa hal yang perlu diperhatikan. Konsultasikan dengan dokter anak.';
    } else {
      label = 'Penyimpangan';
      color = AppColors.error;
      emoji = '❗';
      desc =
          'Disarankan segera konsultasi ke dokter spesialis anak untuk evaluasi lebih lanjut.';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 36)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Hasil KPSP',
              style: AppTypography.headlineLarge.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$score',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: color,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                  TextSpan(
                    text: ' / ${_kpspQuestions.length}',
                    style: AppTypography.headlineLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(
                label,
                style: AppTypography.headlineSmall.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Text(
                desc,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                child: Text(
                  'Selesai',
                  style: AppTypography.headlineSmall.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _allAnswered => _answers.length == _kpspQuestions.length;
  bool get _currentAnswered => _answers.containsKey(_current);
  bool? get _currentAnswer => _answers[_current];
  bool get _isLast => _current == _kpspQuestions.length - 1;

  @override
  Widget build(BuildContext context) {
    final q = _kpspQuestions[_current];

    return Scaffold(
      backgroundColor: AppColors.background,
      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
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
          'Evaluasi KPSP',
          style: AppTypography.headlineMedium.copyWith(
            color: const Color(0xFF9C2752),
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.help_outline_rounded,
              color: AppColors.primary,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFCE4EC)),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ──────────────────────────────────────────────
                  Text(
                    'Evaluasi Perkembangan Anak',
                    style: AppTypography.headlineLarge.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Usia: $_childAgeMonths bulan',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Progress ─────────────────────────────────────────────
                  _buildProgress(),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Question Card ────────────────────────────────────────
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: _buildQuestionCard(q.q, q.hint),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Answer Pills ─────────────────────────────────────────
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: _buildAnswerPills(),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom Action Bar ────────────────────────────────────────────
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ── Progress ──────────────────────────────────────────────────────────────────
  Widget _buildProgress() {
    final progress = (_current + 1) / _kpspQuestions.length;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PROGRESS PENGISIAN',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textHint,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${_current + 1}/${_kpspQuestions.length}',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: progress),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (_, val, __) => LinearProgressIndicator(
              value: val,
              minHeight: 10,
              backgroundColor: const Color(0xFFFFE8EC),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Question Card ─────────────────────────────────────────────────────────────
  Widget _buildQuestionCard(String question, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Illustration placeholder
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Center(
              child: Icon(
                Icons.child_care_rounded,
                size: 72,
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.child_care_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question,
                        style: AppTypography.headlineSmall.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        hint,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Answer Pills ──────────────────────────────────────────────────────────────
  Widget _buildAnswerPills() {
    return Column(
      children: [
        // Ya
        _AnswerPill(
          label: 'Ya, sudah bisa',
          icon: Icons.check_rounded,
          isYes: true,
          isSelected: _currentAnswered && _currentAnswer == true,
          onTap: () => _answer(true),
        ),
        const SizedBox(height: AppSpacing.md),
        // Tidak
        _AnswerPill(
          label: 'Tidak, belum bisa',
          icon: Icons.close_rounded,
          isYes: false,
          isSelected: _currentAnswered && _currentAnswer == false,
          onTap: () => _answer(false),
        ),
      ],
    );
  }

  // ── Bottom Action Bar ─────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Sebelumnya
              GestureDetector(
                onTap: _current > 0 ? _prev : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: _current > 0
                        ? AppColors.surfaceAlt
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.arrow_back_rounded,
                        size: 18,
                        color: _current > 0
                            ? AppColors.textSecondary
                            : Colors.transparent,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Sebelumnya',
                        style: AppTypography.labelLarge.copyWith(
                          color: _current > 0
                              ? AppColors.textSecondary
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Berikutnya / Lihat Hasil
              if (!_isLast)
                GestureDetector(
                  onTap: _next,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Berikutnya',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: _allAnswered && !_isSubmitting ? _submit : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: _allAnswered
                          ? AppColors.primary
                          : AppColors.divider,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Lihat Hasil',
                            style: AppTypography.labelLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Answer Pill ───────────────────────────────────────────────────────────────
class _AnswerPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isYes;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnswerPill({
    required this.label,
    required this.icon,
    required this.isYes,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isYes ? AppColors.secondary : AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected ? activeColor : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : activeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : activeColor,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
