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
  bool _isLoading  = false;
  bool _obscure    = true;
  bool _obscure2   = true;
  bool _formValid  = false;

  @override
  void dispose() {
    _emailCtrl.dispose(); _phoneCtrl.dispose();
    _passCtrl.dispose();  _repassCtrl.dispose();
    super.dispose();
  }

  void _checkValidity() {
    final valid = _emailCtrl.text.contains('@') &&
        _phoneCtrl.text.length >= 10 &&
        _passCtrl.text.length >= 6 &&
        _repassCtrl.text == _passCtrl.text;
    if (_formValid != valid) setState(() => _formValid = valid);
  }

  Future<void> _register() async {
    if (!_formValid) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(Routes.parentForm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -60, left: -60,
            child: Container(
              width: 220, height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.primaryLight.withOpacity(0.28), Colors.transparent],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.pop(),
                          child: Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: AppShadows.card,
                            ),
                            child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.child_care_rounded, color: Colors.white, size: 22),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    Text('Buat Akun Baru', style: AppTypography.displaySmall.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Text('Daftar untuk mulai memantau tumbuh kembang si kecil',
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 28),

                    AppTextField(
                      label: 'Email',
                      hint: 'nama@email.com',
                      controller: _emailCtrl,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _checkValidity(),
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
                      onChanged: (_) => _checkValidity(),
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
                      onChanged: (_) => _checkValidity(),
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
                      onChanged: (_) => _checkValidity(),
                      onFieldSubmitted: (_) => _register(),
                      validator: (v) => (v != _passCtrl.text) ? 'Kata sandi tidak cocok' : null,
                      suffixIcon: IconButton(
                        icon: Icon(_obscure2 ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: AppColors.textHint, size: 20),
                        onPressed: () => setState(() => _obscure2 = !_obscure2),
                      ),
                    ),
                    const SizedBox(height: 28),

                    AppButton.primary(
                      label: 'Daftar',
                      onPressed: _formValid ? _register : null,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    Center(
                      child: GestureDetector(
                        onTap: () => context.go(Routes.login),
                        child: RichText(
                          text: TextSpan(
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                            children: [
                              const TextSpan(text: 'Sudah punya akun? '),
                              TextSpan(text: 'Login di sini',
                                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
