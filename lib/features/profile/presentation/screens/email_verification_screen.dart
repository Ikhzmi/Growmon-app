import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/platform_storage.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  final String? oobCode;

  const EmailVerificationScreen({super.key, this.oobCode});

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen>
    with TickerProviderStateMixin {
  bool _isLoading = false;
  bool _isVerified = false;
  bool _isResending = false;
  String _userEmail = '';
  Timer? _timer;

  late final AnimationController _bgCtrl;
  late final AnimationController _cardCtrl;
  late final Animation<double> _bgFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;

  // ── Palette ────────────────────────────────────────────────────────────────
  static const _crimson = Color(0xFF8B1A4A);
  static const _crimsonMid = Color(0xFFAD2060);
  static const _magenta = Color(0xFFD4246E);
  static const _roseVivid = Color(0xFFE8287A);
  static const _cream = Color(0xFFFAF9F7);
  static const _white = Colors.white;
  static const _textDark = Color(0xFF1A0A10);
  static const _textMed = Color(0xFF6B3F52);
  static const _divider = Color(0xFFEDE0E5);
  static const _success = Color(0xFF4CAF50);
  static const _warning = Color(0xFFFF9800);

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _bgFade = CurvedAnimation(parent: _bgCtrl, curve: Curves.easeOut);
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutQuart));
    _cardFade = CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOut);

    _bgCtrl.forward().then((_) => _cardCtrl.forward());

    final user = FirebaseAuth.instance.currentUser;
    _userEmail = user?.email ?? '';

    // Mulai timer periodik untuk mengecek status verifikasi secara otomatis
    if (user != null && !user.emailVerified) {
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          await currentUser.reload();
          if (currentUser.emailVerified) {
            timer.cancel();
            if (mounted) {
              setState(() {
                _isVerified = true;
              });
            }
          }
        }
      });
    }

    final effectiveOobCode = _getOobCode();
    print('=== EmailVerificationScreen ===');
    print('widget.oobCode: ${widget.oobCode}');
    print('effectiveOobCode: $effectiveOobCode');

    if (effectiveOobCode != null && effectiveOobCode.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _verifyFromLink(effectiveOobCode);
      });
    }
  }

  /// Get oobCode from widget param or sessionStorage (for web deep links)
  String? _getOobCode() {
    if (widget.oobCode != null && widget.oobCode!.isNotEmpty) {
      return widget.oobCode;
    }

    if (kIsWeb) {
      final storage = getPlatformStorage();
      final storedOobCode = storage.getItem('auth_oobCode');
      if (storedOobCode != null && storedOobCode.isNotEmpty) {
        return storedOobCode;
      }
    }

    return null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bgCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyFromLink(String oobCode) async {
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.checkActionCode(oobCode);
      await FirebaseAuth.instance.applyActionCode(oobCode);

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isVerified = true;
        });

        await FirebaseAuth.instance.currentUser?.reload();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Link verifikasi tidak valid atau sudah kedaluwarsa.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _resendVerification() async {
    HapticFeedback.mediumImpact();
    setState(() => _isResending = true);

    try {
      final success =
          await ref.read(authNotifierProvider.notifier).sendEmailVerification();

      if (mounted) {
        setState(() => _isResending = false);

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email verifikasi telah dikirim ulang'),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          final error = ref.read(authNotifierProvider);
          final errorMsg =
              error.hasError && error.error != null
                  ? cleanErrorMessage(error.error!)
                  : 'Gagal mengirim email verifikasi.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMsg), backgroundColor: AppColors.error),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  void _goToLogin() {
    context.go(Routes.login);
  }

  void _goToParentForm() {
    context.go(Routes.parentForm);
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: _crimson,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          _buildBg(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      if (!_isVerified)
                        _circleButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: _goToLogin,
                        ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: SizedBox(
                    height:
                        keyboardVisible
                            ? 0
                            : MediaQuery.of(context).size.height * 0.18,
                    child:
                        keyboardVisible
                            ? const SizedBox.shrink()
                            : FadeTransition(
                              opacity: _bgFade,
                              child: _buildHeroZone(),
                            ),
                  ),
                ),
                Expanded(
                  child: SlideTransition(
                    position: _cardSlide,
                    child: FadeTransition(
                      opacity: _cardFade,
                      child: _buildSheet(keyboardVisible: keyboardVisible),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBg() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF5C0F2D), _crimson, _crimsonMid, _magenta],
              stops: [0.0, 0.35, 0.65, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -50,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _roseVivid.withValues(alpha: 0.22),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        ...List.generate(6, (i) {
          final positions = [
            const Offset(40, 60),
            const Offset(160, 30),
            const Offset(290, 80),
            const Offset(340, 45),
            const Offset(90, 140),
            const Offset(230, 120),
          ];
          return Positioned(
            left: positions[i].dx,
            top: positions[i].dy,
            child: Container(
              width: 3,
              height: 3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _white.withValues(alpha: 0.18),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHeroZone() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: _white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _white.withValues(alpha: 0.22),
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/icon.png',
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                errorBuilder:
                    (ctx, err, stack) => const Icon(
                      Icons.child_friendly_rounded,
                      color: _white,
                      size: 28,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'growmon',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: _white,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheet({bool keyboardVisible = false}) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 40,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        children: [
          if (!keyboardVisible)
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Container(
                width: 36,
                height: 3.5,
                decoration: BoxDecoration(
                  color: _divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                24,
                keyboardVisible ? 14 : 20,
                24,
                bottomPad + 24,
              ),
              child:
                  _isLoading
                      ? _buildLoadingState()
                      : _isVerified
                      ? _buildSuccessState()
                      : _buildAwaitingState(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 48),
        const CircularProgressIndicator(color: _crimsonMid),
        const SizedBox(height: 24),
        Text(
          'Memverifikasi email...',
          style: AppTypography.bodyLarge.copyWith(color: _textMed),
        ),
      ],
    );
  }

  Widget _buildAwaitingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 24),
        Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [const Color(0xFF1976D2), const Color(0xFF1565C0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1976D2).withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.email_outlined,
                size: 48,
                color: Colors.white,
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _roseVivid,
                  border: Border.all(color: _cream, width: 3),
                ),
                child: const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Text(
          'Verifikasi Email Anda',
          style: AppTypography.headlineMedium.copyWith(
            color: _textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        if (_userEmail.isNotEmpty) ...[
          Text(
            'Kami telah mengirim link verifikasi ke:',
            style: AppTypography.bodyMedium.copyWith(color: _textMed),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFCE4EC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF8BBD9)),
            ),
            child: Text(
              _userEmail,
              style: AppTypography.bodyMedium.copyWith(
                color: _crimson,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFE0B2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: _warning, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Cek folder inbox atau spam di email Anda dan klik link verifikasi untuk mengaktifkan akun.',
                  style: AppTypography.bodySmall.copyWith(
                    color: const Color(0xFF6D4C00),
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton.icon(
            onPressed: _isResending ? null : _resendVerification,
            icon:
                _isResending
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.refresh_rounded),
            label: Text(
              _isResending ? 'Mengirim...' : 'Kirim Ulang Email',
              style: AppTypography.labelLarge.copyWith(
                color: _crimsonMid,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: _crimsonMid,
              side: const BorderSide(color: _crimsonMid, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _goToLogin,
          child: RichText(
            text: TextSpan(
              style: AppTypography.bodyMedium.copyWith(color: _textMed),
              children: [
                const TextSpan(text: 'Sudah verifikasi? '),
                TextSpan(
                  text: 'Masuk',
                  style: AppTypography.bodyMedium.copyWith(
                    color: _roseVivid,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 24),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [_success, const Color(0xFF2E7D32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: _success.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 56,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Email Terverifikasi! 🎉',
          style: AppTypography.headlineMedium.copyWith(
            color: _textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Akun Growmon Anda sudah aktif.\nSilakan lengkapi data diri untuk melanjutkan.',
          style: AppTypography.bodyMedium.copyWith(
            color: _textMed,
            height: 1.6,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_crimsonMid, _roseVivid],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: _roseVivid.withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _goToParentForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: _white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Lengkapi Data Diri',
                    style: AppTypography.labelLarge.copyWith(
                      color: _white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: _goToLogin,
          child: Text(
            'Masuk Sekarang',
            style: AppTypography.bodyMedium.copyWith(
              color: _roseVivid,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: _white, size: 20),
      ),
    );
  }
}
