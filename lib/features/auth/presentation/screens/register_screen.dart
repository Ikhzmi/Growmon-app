import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _emailCtrl  = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  final _repassCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscure   = true;
  bool _obscure2  = true;

  @override
  void dispose() {
    _emailCtrl.dispose(); _phoneCtrl.dispose();
    _passCtrl.dispose(); _repassCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(Routes.parentForm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Stack(
        children: [
          // Decorative blobs
          Positioned(
            top: -50, left: -50,
            child: Container(width: 200, height: 200,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFFFFB8CC).withOpacity(0.50), Colors.transparent]))),
          ),
          Positioned(
            bottom: 100, right: -40,
            child: Container(width: 160, height: 160,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFFFFD6E5).withOpacity(0.50), Colors.transparent]))),
          ),

          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Row(
                      children: [
                        _BackButton(),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            boxShadow: AppShadows.card,
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(width: 22, height: 22,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(6)),
                              child: const Icon(Icons.child_care_rounded, size: 13, color: Colors.white)),
                            const SizedBox(width: 6),
                            Text('Growmon', style: AppTypography.labelSmall.copyWith(
                              color: AppColors.primary, fontWeight: FontWeight.w800)),
                          ]),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // White card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [BoxShadow(color: Color(0x12AD2B57), blurRadius: 24, offset: Offset(0, 8))],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Icon
                          Center(
                            child: Container(
                              width: 72, height: 72,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: AppShadows.elevated,
                              ),
                              child: const Icon(Icons.person_add_alt_1_rounded, size: 36, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Center(child: Text('Buat Akun Baru',
                              style: AppTypography.headlineLarge.copyWith(color: AppColors.textPrimary))),
                          const SizedBox(height: 4),
                          Center(child: Text('Mulai pantau tumbuh kembang si kecil',
                              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                          const SizedBox(height: 24),

                          AppTextField(
                            label: 'Email',
                            hint: 'nama@email.com',
                            controller: _emailCtrl,
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Email wajib diisi';
                              if (!v.contains('@')) return 'Format email tidak valid';
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),

                          AppTextField(
                            label: 'No. HP',
                            hint: '08xxxxxxxxxx',
                            controller: _phoneCtrl,
                            prefixIcon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'No. HP wajib diisi';
                              if (v.length < 10) return 'Nomor terlalu pendek';
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),

                          AppTextField(
                            label: 'Kata Sandi',
                            hint: 'Min. 6 karakter',
                            controller: _passCtrl,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.next,
                            validator: (v) => (v == null || v.length < 6) ? 'Min. 6 karakter' : null,
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: AppColors.textHint, size: 20),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          AppTextField(
                            label: 'Ulangi Kata Sandi',
                            hint: 'Ulangi kata sandi',
                            controller: _repassCtrl,
                            prefixIcon: Icons.lock_reset_rounded,
                            obscureText: _obscure2,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _register(),
                            validator: (v) => (v != _passCtrl.text) ? 'Kata sandi tidak cocok' : null,
                            suffixIcon: IconButton(
                              icon: Icon(_obscure2 ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: AppColors.textHint, size: 20),
                              onPressed: () => setState(() => _obscure2 = !_obscure2),
                            ),
                          ),
                          const SizedBox(height: 26),

                          AppButton.primary(label: 'Daftar Sekarang', onPressed: _register, isLoading: _isLoading),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Login link
                  GestureDetector(
                    onTap: () => context.go(Routes.login),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        children: [
                          const TextSpan(text: 'Sudah punya akun?  '),
                          TextSpan(text: 'Masuk',
                              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => context.pop(),
    child: Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: AppShadows.card),
      child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: AppColors.textPrimary),
    ),
  );
}
