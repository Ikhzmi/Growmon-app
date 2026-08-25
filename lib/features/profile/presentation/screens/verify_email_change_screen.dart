import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/app_launcher_utils.dart';
import '../../../../core/utils/platform_storage.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class VerifyEmailChangeScreen extends ConsumerStatefulWidget {
  final String? oobCode;

  const VerifyEmailChangeScreen({super.key, this.oobCode});

  @override
  ConsumerState<VerifyEmailChangeScreen> createState() =>
      _VerifyEmailChangeScreenState();
}

class _VerifyEmailChangeScreenState
    extends ConsumerState<VerifyEmailChangeScreen>
    with TickerProviderStateMixin {
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _isError = false;
  String _errorMessage = '';
  Timer? _pollTimer;

  late final AnimationController _bgCtrl;
  late final AnimationController _cardCtrl;
  late final Animation<double> _bgFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;

  static const _crimson = Color(0xFF8B1A4A);
  static const _crimsonMid = Color(0xFFAD2060);
  static const _magenta = Color(0xFFD4246E);
  static const _roseVivid = Color(0xFFE8287A);
  static const _cream = Color(0xFFFAF9F7);
  static const _white = Colors.white;
  static const _textDark = Color(0xFF1A0A10);
  static const _textMed = Color(0xFF6B3F52);
  static const _success = Color(0xFF4CAF50);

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

    _startVerification();
  }

  void _startVerification() {
    final effectiveOobCode = _getOobCode();

    if (effectiveOobCode != null && effectiveOobCode.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _isLoading = true);
        _verifyFromLink(effectiveOobCode);
      });
    } else {
      // Tidak ada OOB code, cek apakah sudah terverifikasi
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkIfAlreadyVerified();
      });
    }
  }

  Future<void> _checkIfAlreadyVerified() async {
    final repo = ref.read(authRepositoryProvider);
    if (repo.isEmailVerified()) {
      if (mounted) {
        setState(() => _isSuccess = true);
      }
    } else {
      // Belum terverifikasi, mulai polling
      if (mounted) {
        _startPolling();
      }
    }
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final repo = ref.read(authRepositoryProvider);
        await repo.reloadCurrentUser();
        if (mounted) {
          if (repo.isEmailVerified()) {
            timer.cancel();
            setState(() => _isSuccess = true);
          }
        }
      } catch (e) {
        // Error polling, continue
      }
    });
  }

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
    _pollTimer?.cancel();
    _bgCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyFromLink(String oobCode) async {
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    final repo = ref.read(authRepositoryProvider);
    try {
      await repo.checkActionCode(oobCode);
      await repo.applyActionCode(oobCode);
      await repo.reloadCurrentUser();

      _pollTimer?.cancel();
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isSuccess = true;
        });
      }
    } catch (e) {
      // OOB code mungkin sudah diproses (race condition)
      await repo.reloadCurrentUser();

      final isVerified = repo.isEmailVerified();

      _pollTimer?.cancel();
      if (mounted) {
        if (isVerified) {
          setState(() {
            _isLoading = false;
            _isSuccess = true;
          });
        } else {
          setState(() {
            _isLoading = false;
            _isError = true;
            _errorMessage = 'Link verifikasi tidak valid atau sudah kedaluwarsa.';
          });
        }
      }
    }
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
                      if (!_isSuccess)
                        _circleButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => context.go(Routes.profile),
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
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: _white.withValues(alpha: 0.22),
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/icon.png',
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder:
                    (ctx, err, stack) => const Icon(
                      Icons.child_friendly_rounded,
                      color: _white,
                      size: 34,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Growmon',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _white,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: _white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Pantau tumbuh kembang si kecil',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: _white,
                letterSpacing: 0.2,
              ),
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
                : _isSuccess
                ? _buildSuccessState()
                : _isError
                ? _buildErrorState()
                : _buildAwaitingState(),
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
                gradient: const LinearGradient(
                  colors: [Color(0xFF1976D2), Color(0xFF1565C0)],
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
          'Verifikasi Email',
          style: AppTypography.headlineMedium.copyWith(
            color: _textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Kami sedang menunggu verifikasi email Anda.\nBuka email Anda dan klik link verifikasi.',
          style: AppTypography.bodyMedium.copyWith(color: _textMed),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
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
          'Email Terverifikasi!',
          style: AppTypography.headlineMedium.copyWith(
            color: _textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Email akun Growmon Anda telah terverifikasi.\nSilakan login ulang untuk melanjutkan.',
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
          child: ElevatedButton.icon(
            onPressed: () {
              openMobileAppOrWebLogin(context);
            },
            icon: const Icon(Icons.login_rounded),
            label: Text(
              kIsWeb ? 'Buka Aplikasi Growmon' : 'Masuk Kembali',
              style: AppTypography.labelLarge.copyWith(
                color: _white,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _success,
              foregroundColor: _white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 24),
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFE53935), Color(0xFFC62828)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE53935).withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.error_outline_rounded,
            size: 56,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Verifikasi Gagal',
          style: AppTypography.headlineMedium.copyWith(
            color: _textDark,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _errorMessage,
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
          child: ElevatedButton(
            onPressed: () => context.go(Routes.login),
            style: ElevatedButton.styleFrom(
              backgroundColor: _crimsonMid,
              foregroundColor: _white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              'Kembali ke Login',
              style: AppTypography.labelLarge.copyWith(
                color: _white,
                fontWeight: FontWeight.w700,
              ),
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