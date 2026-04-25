import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey        = GlobalKey<FormState>();
  final _identifierCtrl = TextEditingController();
  final _passCtrl       = TextEditingController();
  bool _isLoading  = false;
  bool _obscure    = true;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(Routes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Top gradient blob
          Positioned(
            top: -80, right: -80,
            child: Container(
              width: 260, height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.primaryLight.withOpacity(0.35), Colors.transparent],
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
                    // Back
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: AppShadows.card,
                        ),
                        child: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Avatar
                    Center(
                      child: Container(
                        width: 88, height: 88,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          boxShadow: AppShadows.elevated,
                        ),
                        child: const Icon(Icons.child_care_rounded, size: 46, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 28),

                    Text('Selamat Datang', style: AppTypography.displaySmall.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(height: 4),
                    Text('Masuk untuk melanjutkan pemantauan si kecil',
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 32),

                    AppTextField(
                      label: 'Email / No. HP',
                      hint: 'nama@email.com atau 08xxx',
                      controller: _identifierCtrl,
                      prefixIcon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    AppTextField(
                      label: 'Kata Sandi',
                      controller: _passCtrl,
                      prefixIcon: Icons.lock_outline_rounded,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _login(),
                      validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            color: AppColors.textHint, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),

                    // Lupa sandi
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: GestureDetector(
                          onTap: () => context.push(Routes.resetPassword),
                          child: Text('Lupa Kata Sandi?',
                              style: AppTypography.labelMedium.copyWith(
                                  color: AppColors.primary, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    AppButton.primary(label: 'Masuk', onPressed: _login, isLoading: _isLoading),
                    const SizedBox(height: AppSpacing.xl),

                    Center(
                      child: GestureDetector(
                        onTap: () => context.go(Routes.register),
                        child: RichText(
                          text: TextSpan(
                            style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                            children: [
                              const TextSpan(text: 'Belum punya akun? '),
                              TextSpan(text: 'Daftar sekarang',
                                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    ),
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
