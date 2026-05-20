import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/firebase/firestore_schema.dart';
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
  String? _errorMessage; // pesan error inline (password salah, dll)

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

  /// Fetch role dari Firestore lalu navigate ke dashboard yang sesuai.
  /// Timeout 8 detik — jika gagal tampilkan snackbar dengan opsi retry.
  Future<void> _navigateByRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !mounted) return;

    // Cek apakah email sudah diverifikasi
    if (!user.emailVerified) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showUnverifiedEmailDialog();
      }
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 8));

      if (!mounted) return;

      final role = doc.data()?[FirestoreSchema.fRole] as String? ?? 'parent';
      if (role == AppConstants.roleAdmin) {
        context.go(Routes.adminDashboard);
      } else {
        context.go(Routes.dashboard);
      }
    } on TimeoutException {
      if (mounted) {
        setState(() => _isLoading = false);
        _showNavigationError(
          'Koneksi lambat atau terputus. Silakan coba lagi.',
          retry: true,
        );
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        // Jika Firestore error tapi sudah login, fallback ke parent dashboard
        if (e.code == 'permission-denied') {
          context.go(Routes.dashboard);
        } else {
          setState(() => _isLoading = false);
          _showNavigationError(
            'Gagal memuat data akun: ${e.message ?? "Coba lagi"}',
            retry: true,
          );
        }
      }
    } catch (_) {
      // Fallback ke parent dashboard jika Firestore gagal
      if (mounted) context.go(Routes.dashboard);
    }
  }

  /// Tampilkan dialog untuk email yang belum diverifikasi
  void _showUnverifiedEmailDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFF3E0),
              ),
              child: const Icon(
                Icons.email_outlined,
                color: Color(0xFFFF9800),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Email Belum Diverifikasi',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Silakan verifikasi email Anda terlebih dahulu. Cek inbox atau folder spam email Anda untuk link verifikasi.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: Color(0xFF6B3F52),
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // Kirim ulang email verifikasi
              await ref.read(authNotifierProvider.notifier).sendEmailVerification();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Email verifikasi telah dikirim ulang'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _crimsonMid,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Kirim Ulang'),
          ),
        ],
      ),
    );
  }

  /// Tampilkan snackbar error navigasi, opsional dengan tombol retry.
  void _showNavigationError(String message, {bool retry = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 6),
        action: retry
            ? SnackBarAction(
                label: 'Coba Lagi',
                textColor: Colors.white,
                onPressed: _submit,
              )
            : null,
      ),
    );
  }

  Future<void> _submit() async {
    // Validasi inline — tidak pakai SnackBar agar tetap tampil saat keyboard aktif
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _errorMessage = 'Email dan password harus diisi');
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _isLoading = true;
      _errorMessage = null; // bersihkan error sebelumnya
    });

    try {
      final success = await ref
          .read(authNotifierProvider.notifier)
          .login(
            emailOrPhone: _emailCtrl.text.trim(),
            password: _passCtrl.text,
          );

      if (!mounted) return;

      if (success) {
        await _navigateByRole();
      } else {
        // Tampilkan error dari notifier state secara inline
        final authState = ref.read(authNotifierProvider);
        String msg = 'Email atau password salah. Periksa kembali.';
        authState.whenOrNull(
          error: (error, _) {
            msg = error.toString().replaceAll('Exception: ', '');
          },
        );
        setState(() => _errorMessage = msg);
      }
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _errorMessage = e.toString().replaceAll('Exception: ', ''),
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
      // Kita kelola sendiri keyboard inset agar bisa menyembunyikan hero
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

                // Hero zone — dikecilkan agar form card lebih naik ke atas.
                // Tinggi dikunci ~22% layar sehingga form muncul lebih awal.
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  child: SizedBox(
                    height:
                        keyboardVisible
                            ? 0
                            : MediaQuery.of(context).size.height * 0.22,
                    child:
                        keyboardVisible
                            ? const SizedBox.shrink()
                            : FadeTransition(
                              opacity: _bgFade,
                              child: _buildHeroZone(),
                            ),
                  ),
                ),

                // Form sheet — mengisi sisa ruang & ikut naik dengan keyboard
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
          // Drag handle — sembunyikan saat keyboard tampil untuk hemat ruang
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

          // Seluruh konten form + tombol dalam satu scroll view
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                24,
                keyboardVisible ? 14 : 20,
                24,
                bottomPad + 24,
              ),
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
                  const SizedBox(height: 24),

                  // Email field
                  _fieldLabel('Email'),
                  const SizedBox(height: 8),
                  _inputField(
                    controller: _emailCtrl,
                    hint: 'bunda@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.alternate_email_rounded,
                  ),
                  const SizedBox(height: 16),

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
                  const SizedBox(height: 10),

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
                  const SizedBox(height: 24),

                  // ── Error Banner Inline ───────────────────────────────────
                  // Selalu tampil di dalam scroll — tidak disembunyikan keyboard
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

                  // ── Tombol Masuk Sekarang ─────────────────────────────────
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
                                : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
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

                  // Sembunyikan social login & register link saat keyboard tampil
                  // (user bisa scroll ke bawah untuk akses jika diperlukan)
                  if (!keyboardVisible) ...[
                    const SizedBox(height: 28),

                    // Divider with "atau"
                    Row(
                      children: [
                        Expanded(child: Divider(color: _divider, thickness: 1)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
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
                      onTap:
                          (_isLoading || _isGoogleLoading)
                              ? null
                              : () async {
                                setState(() => _isGoogleLoading = true);
                                try {
                                  final success =
                                      await ref
                                          .read(authNotifierProvider.notifier)
                                          .signInWithGoogle();
                                  if (mounted && success) {
                                    await _navigateByRole();
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          e.toString().replaceAll(
                                            'Exception: ',
                                            '',
                                          ),
                                        ),
                                        backgroundColor: AppColors.error,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isGoogleLoading = false);
                                  }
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
                  ],
                ],
              ),
            ),
          ),
        ],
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
        child:
            isLoading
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
