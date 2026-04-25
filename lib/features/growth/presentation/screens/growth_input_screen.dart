import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';

class GrowthInputScreen extends StatefulWidget {
  const GrowthInputScreen({super.key});
  @override
  State<GrowthInputScreen> createState() => _GrowthInputScreenState();
}

class _GrowthInputScreenState extends State<GrowthInputScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _bbCtrl     = TextEditingController();
  final _tbCtrl     = TextEditingController();
  final _lkCtrl     = TextEditingController();
  bool _isLoading   = false;
  bool _guideExpanded = false;

  // Placeholder: usia anak dalam bulan (akan diambil dari provider)
  final int _childAgeMonths = 0;

  @override
  void dispose() {
    _bbCtrl.dispose(); _tbCtrl.dispose(); _lkCtrl.dispose();
    super.dispose();
  }

  // Referensi normal WHO (placeholder berdasarkan usia)
  Map<String, String> get _reference {
    if (_childAgeMonths >= 6 && _childAgeMonths <= 12) {
      return {'BB': '6–10 kg', 'TB': '63–76 cm', 'LK': '42–46 cm'};
    } else if (_childAgeMonths > 12 && _childAgeMonths <= 24) {
      return {'BB': '8–13 kg', 'TB': '72–88 cm', 'LK': '44–49 cm'};
    }
    return {'BB': '—', 'TB': '—', 'LK': '—'};
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // TODO: wire growth service
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Data pertumbuhan berhasil disimpan!',
            style: AppTypography.bodyMedium.copyWith(color: Colors.white)),
        backgroundColor: AppColors.secondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      ),
    );
    context.pop();
  }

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Input Data', style: AppTypography.headlineMedium),
            Text('Pertumbuhan anak', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradientH,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  boxShadow: AppShadows.elevated,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.child_care_rounded, color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Pengukuran Baru',
                          style: AppTypography.headlineSmall.copyWith(color: Colors.white)),
                      Text('Usia: $_childAgeMonths bulan',
                          style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
                    ]),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              Text('Data Pengukuran', style: AppTypography.headlineSmall),
              const SizedBox(height: 14),

              // BB input
              _BigNumericField(
                controller: _bbCtrl,
                label: 'Berat Badan',
                unit: 'kg',
                icon: Icons.monitor_weight_outlined,
                color: AppColors.primary,
                hint: 'Contoh: 8.5',
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0 || n > 40) return 'Nilai tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // TB input
              _BigNumericField(
                controller: _tbCtrl,
                label: 'Tinggi/Panjang Badan',
                unit: 'cm',
                icon: Icons.height_rounded,
                color: AppColors.secondary,
                hint: 'Contoh: 72.0',
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0 || n > 200) return 'Nilai tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // LK input
              _BigNumericField(
                controller: _lkCtrl,
                label: 'Lingkar Kepala',
                unit: 'cm',
                icon: Icons.circle_outlined,
                color: const Color(0xFF7B1FA2),
                hint: 'Contoh: 45.0',
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0 || n > 70) return 'Nilai tidak valid';
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Reference card
              AppCard(
                elevated: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.info_outline_rounded, color: AppColors.secondary, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Rentang Normal WHO',
                            style: AppTypography.headlineSmall.copyWith(color: AppColors.secondary)),
                        Text(_childAgeMonths > 0 ? 'Usia $_childAgeMonths bulan' : 'Referensi umum',
                            style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
                      ]),
                    ]),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _RefItem(label: 'BB', value: _reference['BB']!, color: AppColors.primary),
                        _RefItem(label: 'TB', value: _reference['TB']!, color: AppColors.secondary),
                        _RefItem(label: 'LK', value: _reference['LK']!, color: const Color(0xFF7B1FA2)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Guide accordion
              GestureDetector(
                onTap: () => setState(() => _guideExpanded = !_guideExpanded),
                child: AppCard(
                  child: Column(
                    children: [
                      Row(children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.help_outline_rounded, color: AppColors.primary, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text('Panduan Pengukuran', style: AppTypography.headlineSmall),
                        const Spacer(),
                        AnimatedRotation(
                          turns: _guideExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textHint),
                        ),
                      ]),
                      if (_guideExpanded) ...[
                        const SizedBox(height: 14),
                        const Divider(color: AppColors.divider),
                        const SizedBox(height: 10),
                        ...[
                          _GuideItem(icon: Icons.monitor_weight_outlined, color: AppColors.primary,
                              text: 'Timbang BB dengan timbangan digital. Anak tanpa pakaian atau pakaian minimal.'),
                          _GuideItem(icon: Icons.height_rounded, color: AppColors.secondary,
                              text: 'Ukur panjang badan dalam posisi tidur (<2 th) atau berdiri (≥2 th).'),
                          _GuideItem(icon: Icons.circle_outlined, color: const Color(0xFF7B1FA2),
                              text: 'Ukur lingkar kepala di atas alis dan telinga, melewati bagian kepala terbesar.'),
                        ],
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),
              AppButton.primary(label: 'Simpan Data', onPressed: _submit, isLoading: _isLoading,
                  icon: Icons.save_outlined),
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Big Numeric Field ─────────────────────────────────────────────────────────
class _BigNumericField extends StatefulWidget {
  final TextEditingController controller;
  final String label, unit, hint;
  final IconData icon;
  final Color color;
  final String? Function(String?)? validator;
  const _BigNumericField({required this.controller, required this.label, required this.unit,
      required this.hint, required this.icon, required this.color, this.validator});
  @override
  State<_BigNumericField> createState() => _BigNumericFieldState();
}

class _BigNumericFieldState extends State<_BigNumericField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: _focused ? widget.color : AppColors.border,
          width: _focused ? 2 : 1,
        ),
        boxShadow: _focused ? [
          BoxShadow(color: widget.color.withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 4))
        ] : AppShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(widget.icon, color: widget.color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.label,
                      style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
                  Focus(
                    onFocusChange: (f) => setState(() => _focused = f),
                    child: TextFormField(
                      controller: widget.controller,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
                      style: AppTypography.displaySmall.copyWith(
                          color: AppColors.textPrimary, fontWeight: FontWeight.w800),
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        hintStyle: AppTypography.headlineSmall.copyWith(color: AppColors.textHint),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      validator: widget.validator,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(widget.unit,
                  style: AppTypography.headlineSmall.copyWith(color: widget.color, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RefItem extends StatelessWidget {
  final String label, value;
  final Color color;
  const _RefItem({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
    const SizedBox(height: 4),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(value, style: AppTypography.labelMedium.copyWith(color: color, fontWeight: FontWeight.w700)),
    ),
  ]);
}

class _GuideItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _GuideItem({required this.icon, required this.color, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 30, height: 30,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 16)),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
    ]),
  );
}
