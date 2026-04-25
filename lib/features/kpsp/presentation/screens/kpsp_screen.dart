import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_card.dart';

// KPSP questions dataset (usia 9 bulan, contoh)
const _kpspQuestions = [
  'Apakah bayi dapat duduk sendiri tanpa bantuan?',
  'Apakah bayi dapat mengucapkan "mama" atau "papa" walau belum tepat?',
  'Apakah bayi memegang mainan dengan dua tangan?',
  'Apakah bayi merespons saat dipanggil namanya?',
  'Apakah bayi dapat berdiri dengan berpegangan selama beberapa detik?',
  'Apakah bayi menjangkau dan mengambil mainan kecil?',
  'Apakah bayi memindahkan mainan dari satu tangan ke tangan lain?',
  'Apakah bayi merespons cermin dengan senyuman atau vokalisasi?',
  'Apakah bayi makan sendiri meski belum terampil?',
  'Apakah bayi bermain cilukba/petak umpet?',
];

class KpspScreen extends StatefulWidget {
  const KpspScreen({super.key});
  @override
  State<KpspScreen> createState() => _KpspScreenState();
}

class _KpspScreenState extends State<KpspScreen> with SingleTickerProviderStateMixin {
  int _current = 0;
  final Map<int, bool> _answers = {};
  bool _isSubmitting = false;
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _slideAnim = Tween<Offset>(begin: const Offset(0.15, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _fadeAnim  = CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut);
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
      Future.delayed(const Duration(milliseconds: 300), _nextQuestion);
    }
  }

  void _nextQuestion() {
    if (_current < _kpspQuestions.length - 1) {
      _slideCtrl.reset();
      setState(() => _current++);
      _slideCtrl.forward();
    }
  }

  void _prevQuestion() {
    if (_current > 0) {
      _slideCtrl.reset();
      setState(() => _current--);
      _slideCtrl.forward();
    }
  }

  Future<void> _submit() async {
    HapticFeedback.mediumImpact();
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2)); // TODO: wire KPSP service
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    final score = _answers.values.where((v) => v).length;
    _showResult(score);
  }

  void _showResult(int score) {
    String interpretation;
    Color color;
    if (score >= 9) {
      interpretation = 'Sesuai Usia ✓';
      color = AppColors.secondary;
    } else if (score >= 7) {
      interpretation = 'Meragukan ⚠';
      color = const Color(0xFFF59E0B);
    } else {
      interpretation = 'Penyimpangan ✗';
      color = AppColors.error;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(28),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 24),
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.12)),
              child: Icon(score >= 9 ? Icons.check_circle_rounded : Icons.info_rounded,
                  color: color, size: 44),
            ),
            const SizedBox(height: 16),
            Text('Hasil KPSP', style: AppTypography.headlineLarge),
            const SizedBox(height: 8),
            Text('Skor: $score dari 10',
                style: AppTypography.displaySmall.copyWith(color: color, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(interpretation,
                  style: AppTypography.headlineSmall.copyWith(color: color, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () { Navigator.pop(context); context.pop(); },
                child: const Text('Selesai'),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  bool get _allAnswered => _answers.length == _kpspQuestions.length;
  double get _progress => (_current + 1) / _kpspQuestions.length;
  bool get _currentAnswered => _answers.containsKey(_current);
  bool? get _currentAnswer => _answers[_current];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface, borderRadius: BorderRadius.circular(12),
                boxShadow: AppShadows.card,
              ),
              child: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppColors.textPrimary),
            ),
          ),
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Evaluasi KPSP', style: AppTypography.headlineMedium),
          Text('${_current + 1} dari ${_kpspQuestions.length} pertanyaan',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
        ]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Progres', style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
                    Text('${(_progress * 100).toInt()}%',
                        style: AppTypography.labelSmall.copyWith(
                            color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 8,
                    backgroundColor: AppColors.primaryContainer,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Question card
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: AppCard(
                    elevated: true,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question number badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradientH,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text('Pertanyaan ${_current + 1}',
                              style: AppTypography.labelSmall.copyWith(
                                  color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(height: 20),
                        Expanded(
                          child: Center(
                            child: Text(
                              _kpspQuestions[_current],
                              style: AppTypography.headlineMedium.copyWith(
                                  color: AppColors.textPrimary, height: 1.5),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // YA / TIDAK buttons
                        Row(
                          children: [
                            Expanded(
                              child: _AnswerButton(
                                label: 'YA',
                                icon: Icons.check_rounded,
                                isSelected: _currentAnswered && _currentAnswer == true,
                                isYes: true,
                                onTap: () => _answer(true),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _AnswerButton(
                                label: 'TIDAK',
                                icon: Icons.close_rounded,
                                isSelected: _currentAnswered && _currentAnswer == false,
                                isYes: false,
                                onTap: () => _answer(false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Navigation
            Row(
              children: [
                if (_current > 0)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _prevQuestion,
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                      label: const Text('Sebelumnya'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        foregroundColor: AppColors.textSecondary,
                      ),
                    ),
                  ),
                if (_current > 0) const SizedBox(width: 12),
                if (_current < _kpspQuestions.length - 1)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _currentAnswered ? _nextQuestion : null,
                      icon: const Text('Selanjutnya'),
                      label: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    ),
                  ),
                if (_current == _kpspQuestions.length - 1)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _allAnswered && !_isSubmitting ? _submit : null,
                      child: _isSubmitting
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Lihat Hasil'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

// ── Answer Button ─────────────────────────────────────────────────────────────
class _AnswerButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isSelected, isYes;
  final VoidCallback onTap;
  const _AnswerButton({required this.label, required this.icon, required this.isSelected,
      required this.isYes, required this.onTap});
  @override
  State<_AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<_AnswerButton> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100),
        lowerBound: 0.95, upperBound: 1.0, value: 1.0);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Color get _bg => widget.isSelected
      ? (widget.isYes ? AppColors.secondary : AppColors.error)
      : AppColors.surfaceAlt;
  Color get _fg => widget.isSelected ? Colors.white : AppColors.textSecondary;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => _ctrl.reverse(),
    onTapUp: (_) { _ctrl.forward(); widget.onTap(); },
    onTapCancel: () => _ctrl.forward(),
    child: AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Transform.scale(scale: _ctrl.value, child: child),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 68,
        decoration: BoxDecoration(
          color: _bg,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: widget.isSelected
                ? (widget.isYes ? AppColors.secondary : AppColors.error)
                : AppColors.border,
            width: widget.isSelected ? 2 : 1,
          ),
          boxShadow: widget.isSelected ? AppShadows.elevated : AppShadows.card,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, color: _fg, size: 22),
            const SizedBox(width: 8),
            Text(widget.label,
                style: AppTypography.headlineMedium.copyWith(color: _fg, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    ),
  );
}
