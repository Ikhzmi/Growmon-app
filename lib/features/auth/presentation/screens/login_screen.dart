import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// LOGIN SCREEN — Redesign (Modern / Refined)
// Changes:
//   • Hero section: removed headline & subtitle text → clean visual space only
//   • Form card: no emoji, polished field design, refined typography
//   • Footer (CTA button): fixed at bottom, never scrolls
//   • Overall: tighter palette, premium feel
// ─────────────────────────────────────────────────────────────────────────────

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  late final AnimationController _bgCtrl;
  late final AnimationController _cardCtrl;
  late final Animation<double> _bgFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;

  // ── Palette ────────────────────────────────────────────────────────────────
  static const _crimson = Color(0xFF8B1A4A); // deep hero bg
  static const _crimsonMid = Color(0xFFAD2060); // gradient mid
  static const _magenta = Color(0xFFD4246E); // gradient accent
  static const _roseVivid = Color(0xFFE8287A); // primary action
  static const _roseSoft = Color(0xFFFFF0F6); // field bg tint
  static const _cream = Color(0xFFFAF9F7); // sheet bg
  static const _white = Colors.white;
  static const _textDark = Color(0xFF1A0A10);
  static const _textMed = Color(0xFF6B3F52);
  static const _textLight = Color(0xFFB08090);
  static const _fieldBorder = Color(0xFFE8D5DC);
  static const _divider = Color(0xFFEDE0E5);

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
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _bgCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Email dan password harus diisi'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    try {
      // Gunakan return value langsung — jangan baca authStateProvider
      // karena stream belum terupdate saat await selesai (race condition).
      final success = await ref
          .read(authNotifierProvider.notifier)
          .login(
            emailOrPhone: _emailCtrl.text.trim(),
            password: _passCtrl.text,
          );

      if (!mounted) return;

      if (success) {
        context.go(Routes.dashboard);
      } else {
        // Baca pesan error dari notifier state
        final authState = ref.read(authNotifierProvider);
        final errorMsg = authState.maybeWhen(
          error: (e, _) {
            if (e is AppException) return e.message;
            return e.toString().replaceAll('Exception: ', '');
          },
          orElse: () => 'Login gagal. Coba lagi.',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = e is AppException
            ? e.message
            : e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _crimson,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Background ──────────────────────────────────────────────────
          _buildBg(),

          // ── Main layout ─────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      _circleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            context.go(Routes.welcome);
                          }
                        },
                      ),
                    ],
                  ),
                ),

                // Hero zone — logo / wordmark only, no text clutter
                Expanded(
                  flex: 3,
                  child: FadeTransition(
                    opacity: _bgFade,
                    child: _buildHeroZone(),
                  ),
                ),

                // Form sheet — scrollable region
                Expanded(
                  flex: 7,
                  child: SlideTransition(
                    position: _cardSlide,
                    child: FadeTransition(
                      opacity: _cardFade,
                      child: _buildSheet(),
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

  // ── Background ─────────────────────────────────────────────────────────────
  Widget _buildBg() {
    return Stack(
      children: [
        // Base gradient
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
        // Radial glow top-right
        Positioned(
          top: -80,
          right: -50,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [_roseVivid.withOpacity(0.22), Colors.transparent],
              ),
            ),
          ),
        ),
        // Subtle dot constellation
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
                color: _white.withOpacity(0.18),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── Hero Zone ──────────────────────────────────────────────────────────────
  // Clean — shows wordmark + minimal decoration only. No headline text.
  Widget _buildHeroZone() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // App icon container
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _white.withOpacity(0.22), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/icon.png',
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => const Icon(
                      Icons.child_friendly_rounded,
                      color: _white,
                      size: 34,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Wordmark
          const Text(
            'growmon',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _white,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 6),
          // Short elegant tagline — single line, understated
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: _white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Pantau tumbuh kembang si kecil',
              style: TextStyle(
                fontFamily: 'Poppins',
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

  // ── Sheet ──────────────────────────────────────────────────────────────────
  Widget _buildSheet() {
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
          // Drag handle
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

          // Scrollable form content
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const Text(
                    'Masuk ke Akun',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Masukkan detail akun Anda untuk melanjutkan',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: _textLight,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Email field
                  _fieldLabel('Email'),
                  const SizedBox(height: 8),
                  _inputField(
                    controller: _emailCtrl,
                    hint: 'bunda@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.alternate_email_rounded,
                  ),
                  const SizedBox(height: 20),

                  // Password field
                  _fieldLabel('Password'),
                  const SizedBox(height: 8),
                  _inputField(
                    controller: _passCtrl,
                    hint: '••••••••',
                    obscure: _obscure,
                    prefixIcon: Icons.lock_outline_rounded,
                    suffixIcon: GestureDetector(
                      onTap: () => setState(() => _obscure = !_obscure),
                      child: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: _textLight,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () => context.push(Routes.resetPassword),
                      child: const Text(
                        'Lupa Password?',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _roseVivid,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Divider with "atau"
                  Row(
                    children: [
                      Expanded(child: Divider(color: _divider, thickness: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: const Text(
                          'atau lanjutkan dengan',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11.5,
                            color: _textLight,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: _divider, thickness: 1)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Social login button - Google only
                  _socialButtonWithImage(
                    imagePath: 'assets/images/icon_google.png',
                    label: 'Masuk dengan Google',
                    isLoading: _isGoogleLoading,
                    onTap: (_isLoading || _isGoogleLoading)
                        ? null
                        : () async {
                            setState(() => _isGoogleLoading = true);
                            try {
                              final success = await ref
                                  .read(authNotifierProvider.notifier)
                                  .signInWithGoogle();
                              if (!mounted) return;
                              if (success) {
                                context.go(Routes.dashboard);
                              } else {
                                // Dibatalkan user atau gagal silent
                                final authState = ref.read(authNotifierProvider);
                                final errorMsg = authState.maybeWhen(
                                  error: (e, _) {
                                    if (e is AppException) return e.message;
                                    return e.toString().replaceAll('Exception: ', '');
                                  },
                                  orElse: () => null,
                                );
                                if (errorMsg != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(errorMsg),
                                      backgroundColor: AppColors.error,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      e.toString().replaceAll('Exception: ', ''),
                                    ),
                                    backgroundColor: AppColors.error,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            } finally {
                              if (mounted) setState(() => _isGoogleLoading = false);
                            }
                          },
                  ),

                  const SizedBox(height: 24),

                  // Register link
                  Center(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: _textLight,
                        ),
                        children: [
                          const TextSpan(text: 'Belum punya akun? '),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () => context.go(Routes.register),
                              child: const Text(
                                'Daftar Sekarang',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _roseVivid,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // ── Fixed Footer CTA — never scrolls ──────────────────────────────
          _buildFixedFooter(),
        ],
      ),
    );
  }

  // ── Fixed Footer ───────────────────────────────────────────────────────────
  Widget _buildFixedFooter() {
    return Container(
      decoration: BoxDecoration(
        color: _cream,
        border: Border(top: BorderSide(color: _divider, width: 1)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 14,
        bottom: MediaQuery.of(context).padding.bottom + 14,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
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
                color: _roseVivid.withOpacity(0.36),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: _white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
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
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'Masuk Sekarang',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
          ),
        ),
      ),
    );
  }

  // ── Field Label ─────────────────────────────────────────────────────────────
  Widget _fieldLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: _textMed,
      letterSpacing: 0.8,
    ),
  );

  // ── Input Field ─────────────────────────────────────────────────────────────
  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _roseSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _fieldBorder, width: 1.2),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscure,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: _textDark,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13.5,
            color: _textLight,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Icon(prefixIcon, color: _textLight, size: 20),
          ),
          suffixIcon:
              suffixIcon != null
                  ? Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: suffixIcon,
                  )
                  : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 0,
          ),
          isDense: true,
        ),
      ),
    );
  }

  // ── Social Button with Image ────────────────────────────────────────────────
  Widget _socialButtonWithImage({
    required String imagePath,
    required String label,
    required VoidCallback? onTap,
    bool isLoading = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 48,
        decoration: BoxDecoration(
          color: isLoading ? const Color(0xFFF5F5F5) : _white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isLoading ? const Color(0xFFDDDDDD) : _fieldBorder,
            width: 1.2,
          ),
        ),
        child: isLoading
            ? const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(_crimsonMid),
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    imagePath,
                    width: 20,
                    height: 20,
                    errorBuilder:
                        (_, __, ___) => const Icon(
                          Icons.g_mobiledata_rounded,
                          color: _textMed,
                          size: 20,
                        ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _textMed,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ── Circle Button ───────────────────────────────────────────────────────────
  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.14),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}