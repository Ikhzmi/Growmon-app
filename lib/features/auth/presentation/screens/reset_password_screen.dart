import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen>
    with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  bool _sent = false;
  bool _isLoading = false;
  String? _errorMessage;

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
    _bgCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = 'Email harus diisi');
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _errorMessage = 'Format email tidak valid');
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await ref
          .read(authNotifierProvider.notifier)
          .resetPassword(email);

      if (!mounted) return;

      if (success) {
        setState(() => _sent = true);
      } else {
        final error = ref.read(authNotifierProvider);
        final errorMsg =
            error.hasError
                ? error.error.toString().replaceAll('Exception: ', '')
                : 'Gagal mengirim link reset. Periksa email Anda.';
        setState(() => _errorMessage = errorMsg);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMessage = e.toString().replaceAll('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
          // ── Background ──────────────────────────────────────────────────
          _buildBg(),

          // ── Main layout ─────────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Back button row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      _circleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => context.pop(),
                      ),
                    ],
                  ),
                ),

                // Hero zone
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: SizedBox(
                    height:
                        keyboardVisible
                            ? 0
                            : MediaQuery.of(context).size.height * 0.20,
                    child:
                        keyboardVisible
                            ? const SizedBox.shrink()
                            : FadeTransition(
                              opacity: _bgFade,
                              child: _buildHeroZone(),
                            ),
                  ),
                ),

                // Sheet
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
        // Radial glow
        Positioned(
          top: -80,
          right: -50,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [_roseVivid.withValues(alpha: 0.22), Colors.transparent],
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
                color: _white.withValues(alpha: 0.18),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── Hero Zone ──────────────────────────────────────────────────────────────
  Widget _buildHeroZone() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // App icon container
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: _white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _white.withValues(alpha: 0.22), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                'assets/images/icon.png',
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => const Icon(
                      Icons.child_friendly_rounded,
                      color: _white,
                      size: 30,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'growmon',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _white,
              letterSpacing: 2.0,
            ),
          ),
        ],
      ),
    );
  }

  // ── Sheet ──────────────────────────────────────────────────────────────────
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
              child: _sent ? _buildSuccessState() : _buildFormState(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Success State ──────────────────────────────────────────────────────────
  Widget _buildSuccessState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 16),
        // Success Icon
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
              gradient: const LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              size: 48,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Email Terkirim! 🎉',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _textDark,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          'Link reset kata sandi telah dikirim ke\n${_emailCtrl.text}\n\nSilakan cek inbox atau folder spam Anda.',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13.5,
            color: _textMed,
            height: 1.6,
            fontWeight: FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),

        // Resend Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _fieldBorder, width: 1.2),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: _crimsonMid,
                size: 24,
              ),
              SizedBox(height: 8),
              Text(
                'Tidak menerima email? Periksa folder spam atau coba kirim ulang.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: _textMed,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // Back to Login Button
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
            child: ElevatedButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: _white, size: 18),
              label: const Text(
                'Kembali ke Login',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: _white,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Form State ─────────────────────────────────────────────────────────────
  Widget _buildFormState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title & description
        const Text(
          'Lupa Kata Sandi?',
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
          'Tenang! Masukkan email Anda dan kami akan kirimkan tautan untuk mengatur ulang kata sandi.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: _textLight,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),

        // Email field
        _fieldLabel('Alamat Email'),
        const SizedBox(height: 8),
        _inputField(
          controller: _emailCtrl,
          hint: 'bunda@email.com',
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.alternate_email_rounded,
        ),
        const SizedBox(height: 24),

        // Error Banner
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child:
              _errorMessage != null
                  ? Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F0),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFFCDD2),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFD32F2F),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFB71C1C),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                  : const SizedBox.shrink(),
        ),

        // Submit Button
        SizedBox(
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
                  color: _roseVivid.withValues(alpha: 0.36),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _sendReset,
              icon: const Icon(Icons.send_rounded, color: _white, size: 16),
              label: const Text(
                'Kirim Link Reset',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _white,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 28),

        // Back to Login link
        Center(
          child: GestureDetector(
            onTap: () => context.pop(),
            child: RichText(
              textAlign: TextAlign.center,
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: _textMed,
                  fontWeight: FontWeight.w400,
                ),
                children: [
                  TextSpan(text: 'Ingat kata sandi? '),
                  TextSpan(
                    text: 'Masuk',
                    style: TextStyle(
                      color: _roseVivid,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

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

  // ── Field Label ─────────────────────────────────────────────────────────────
  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: _textMed,
        letterSpacing: 0.8,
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
          color: Colors.white.withValues(alpha: 0.14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
