import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/kpsp_engine.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../providers/kpsp_provider.dart';

class KpspScreen extends ConsumerStatefulWidget {
  const KpspScreen({super.key});
  @override
  ConsumerState<KpspScreen> createState() => _KpspScreenState();
}

class _KpspScreenState extends ConsumerState<KpspScreen>
    with SingleTickerProviderStateMixin {
  int _current = 0;
  final Map<String, bool> _answers = {};
  late AnimationController _slideCtrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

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

  void _answer(String qId, bool val, List<KpspQuestion> questions) {
    HapticFeedback.lightImpact();
    setState(() => _answers[qId] = val);
    if (_current < questions.length - 1) {
      Future.delayed(const Duration(milliseconds: 300), () => _next(questions));
    }
  }

  void _next(List<KpspQuestion> questions) {
    if (_current < questions.length - 1 && mounted) {
      _slideCtrl.reset();
      setState(() => _current++);
      _slideCtrl.forward();
    }
  }

  void _prev() {
    if (_current > 0 && mounted) {
      _slideCtrl.reset();
      setState(() => _current--);
      _slideCtrl.forward();
    }
  }

  Future<void> _submitAndReturn(String childId, int ageMonths) async {
    HapticFeedback.mediumImpact();

    final effectiveAgeGroup = KpspEngine.instance.getEffectiveAgeGroup(
      ageMonths,
    );
    final notifier = ref.read(kpspNotifierProvider(childId).notifier);

    try {
      final success = await notifier.submit(
        answers: _answers,
        ageGroup: effectiveAgeGroup,
      );

      if (!mounted) return;

      if (success) {
        // Tampilkan notifikasi sukses dengan animasi
        _showSuccessAnimation(
          title: 'Evaluasi Tersimpan!',
          message: 'Data KPSP si kecil berhasil disimpan.',
          icon: Icons.check_circle_rounded,
          childId: childId,
        );
      } else {
        final state = ref.read(kpspNotifierProvider(childId));
        final errorMessage =
            state.hasError
                ? state.error.toString()
                : 'Gagal menyimpan data. Coba lagi.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSuccessAnimation({
    required String title,
    required String message,
    required IconData icon,
    String? childId,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => _SuccessPopup(
        title: title,
        message: message,
        icon: icon,
        onDismiss: () {
          Navigator.pop(ctx);
          if (childId != null && childId.isNotEmpty) {
            context.go('/child/$childId', extra: {
              'title': 'Evaluasi Tersimpan!',
              'message': 'Data KPSP si kecil berhasil disimpan.',
              'icon': Icons.check_circle_rounded,
            });
          } else {
            context.go(Routes.dashboard);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedChild = ref.watch(selectedChildProvider);

    if (selectedChild == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(Routes.dashboard);
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final childDetailAsync = ref.watch(childDetailProvider(selectedChild));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && mounted) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(Routes.dashboard);
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          shadowColor: const Color(0x1AF06292),
          surfaceTintColor: Colors.white,
          leading: IconButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(Routes.dashboard);
              }
            },
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primary,
            ),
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
        body: childDetailAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                SkeletonCard(height: 200),
                SizedBox(height: 20),
                SkeletonCard(height: 80),
                SizedBox(height: 12),
                SkeletonCard(height: 80),
              ],
            ),
          ),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (child) {
            if (child == null) {
              return const Center(child: Text('Data anak tidak ditemukan'));
            }

            // ✅ Ambil kelompok usia KPSP yang berlaku (mis. 13 bln → grup 12 bln)
            final effectiveAge = KpspEngine.instance.getEffectiveAgeGroup(
              child.ageMonths,
            );
            final questions = ref.watch(kpspQuestionsProvider(child.ageMonths));
            if (questions.isEmpty) {
              return const Center(
                child: Text('Tidak ada pertanyaan untuk usia ini.'),
              );
            }

            return _buildContent(
              child.ageMonths,
              effectiveAge,
              questions,
              selectedChild,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          SkeletonCard(height: 200),
          SizedBox(height: 20),
          SkeletonCard(height: 80),
          SizedBox(height: 12),
          SkeletonCard(height: 80),
        ],
      ),
    );
  }

  Widget _buildContent(
    int ageMonths,
    int effectiveAge,
    List<KpspQuestion> questions,
    String childId,
  ) {
    final q = questions[_current];
    final kpspState = ref.watch(kpspNotifierProvider(childId));
    final isSubmitting = kpspState.isLoading;

    final allAnswered = _answers.length == questions.length;
    final currentAnswered = _answers.containsKey(q.no.toString());
    final currentAnswer = _answers[q.no.toString()];
    final isLast = _current == questions.length - 1;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Evaluasi Perkembangan Anak',
                  style: AppTypography.headlineLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                // Tunjukkan usia anak + kelompok evaluasi KPSP yang berlaku
                RichText(
                  text: TextSpan(
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(text: 'Usia anak: $ageMonths bulan'),
                      if (effectiveAge != ageMonths)
                        TextSpan(
                          text: '  •  Kelompok evaluasi: $effectiveAge bulan',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.primaryLight,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                _buildProgress(questions.length),
                const SizedBox(height: AppSpacing.xl),

                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: _buildQuestionCard(
                      q.question,
                      q.domain,
                      q.imagePath,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                FadeTransition(
                  opacity: _fadeAnim,
                  child: _buildAnswerPills(
                    q.no.toString(),
                    currentAnswered,
                    currentAnswer,
                    questions,
                  ),
                ),
              ],
            ),
          ),
        ),

        _buildBottomBar(
          questions,
          isLast,
          allAnswered,
          currentAnswered,
          isSubmitting,
          childId,
          ageMonths,
        ),
      ],
    );
  }

  Widget _buildProgress(int totalQuestions) {
    final progress = (_current + 1) / totalQuestions;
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
              '${_current + 1}/$totalQuestions',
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
            builder:
                (ctx, val, child) => LinearProgressIndicator(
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

  Widget _buildQuestionCard(String question, String hint, String? imagePath) {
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
          // ── Area Gambar ──────────────────────────────────────────────
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: imagePath != null
                ? Image.asset(
                    imagePath,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => _buildImagePlaceholder(),
                  )
                : _buildImagePlaceholder(),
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

  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 200,
      color: AppColors.surfaceAlt,
      child: Center(
        child: Icon(
          Icons.child_care_rounded,
          size: 72,
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  Widget _buildAnswerPills(
    String qId,
    bool currentAnswered,
    bool? currentAnswer,
    List<KpspQuestion> questions,
  ) {
    return Column(
      children: [
        _AnswerPill(
          label: 'Ya, sudah bisa',
          icon: Icons.check_rounded,
          isYes: true,
          isSelected: currentAnswered && currentAnswer == true,
          onTap: () => _answer(qId, true, questions),
        ),
        const SizedBox(height: AppSpacing.md),
        _AnswerPill(
          label: 'Tidak, belum bisa',
          icon: Icons.close_rounded,
          isYes: false,
          isSelected: currentAnswered && currentAnswer == false,
          onTap: () => _answer(qId, false, questions),
        ),
      ],
    );
  }

  Widget _buildBottomBar(
    List<KpspQuestion> questions,
    bool isLast,
    bool allAnswered,
    bool currentAnswered,
    bool isSubmitting,
    String childId,
    int ageMonths,
  ) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: GestureDetector(
                  onTap: _current > 0 ? _prev : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _current > 0
                              ? AppColors.surfaceAlt
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_rounded,
                          size: 18,
                          color:
                              _current > 0
                                  ? AppColors.textSecondary
                                  : Colors.transparent,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            'Sebelumnya',
                            style: AppTypography.labelLarge.copyWith(
                              color:
                                  _current > 0
                                      ? AppColors.textSecondary
                                      : Colors.transparent,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: AppSpacing.sm),

              if (!isLast)
                Flexible(
                  child: GestureDetector(
                    onTap:
                        currentAnswered
                            ? () => _next(questions)
                            : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Harap jawab pertanyaan ini terlebih dahulu',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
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
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Berikutnya',
                              style: AppTypography.labelLarge.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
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
                  ),
                )
              else
                Flexible(
                  child: GestureDetector(
                    onTap:
                        isSubmitting
                            ? null
                            : () {
                              if (!allAnswered) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Harap jawab semua pertanyaan KPSP',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              } else {
                                _submitAndReturn(childId, ageMonths);
                              }
                            },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child:
                          isSubmitting
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                              : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.save_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Simpan & Kembali',
                                        style: AppTypography.labelLarge.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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

// ── Success Popup Animation ─────────────────────────────────────────────────
class _SuccessPopup extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final VoidCallback onDismiss;

  const _SuccessPopup({
    required this.title,
    required this.message,
    required this.icon,
    required this.onDismiss,
  });

  @override
  State<_SuccessPopup> createState() => _SuccessPopupState();
}

class _SuccessPopupState extends State<_SuccessPopup>
    with SingleTickerProviderStateMixin {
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

    // Auto dismiss after 2.5 seconds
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
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated check circle
                ScaleTransition(
                  scale: _checkAnim,
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.secondary,
                          AppColors.secondary.withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.secondary.withValues(alpha: 0.3),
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
                // Title
                Text(
                  widget.title,
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                // Message
                Text(
                  widget.message,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // Progress indicator & dismiss button
                Column(
                  children: [
                    AnimatedBuilder(
                      animation: _checkAnim,
                      builder: (context, child) {
                        return LinearProgressIndicator(
                          value: _checkAnim.value,
                          backgroundColor: AppColors.surfaceAlt,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.secondary,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: widget.onDismiss,
                      child: Text(
                        'Kembali ke Dashboard',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
          boxShadow:
              isSelected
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
                color:
                    isSelected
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
