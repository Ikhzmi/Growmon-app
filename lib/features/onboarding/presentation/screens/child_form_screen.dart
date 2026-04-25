import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_pill_selector.dart';
import '../../../../shared/widgets/app_checkbox_list.dart';

class ChildFormScreen extends StatefulWidget {
  const ChildFormScreen({super.key});

  @override
  State<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends State<ChildFormScreen> {
  final _namaCtrl        = TextEditingController();
  final _tempatLahirCtrl = TextEditingController();
  final _persalinanLainCtrl = TextEditingController();

  DateTime? _tanggalLahir;
  String? _jenisKelamin;
  String? _jenisPersalinan;
  List<String> _imunisasi = [];
  bool _isLoading = false;
  bool _showPersalinanLain = false;

  static const _imunisasiItems = [
    'BCG', 'DPT 1', 'DPT 2',
    'DPT 3', 'Polio 1', 'Polio 2',
    'Polio 3', 'Polio 4', 'Campak',
  ];

  int get _ageMonths {
    if (_tanggalLahir == null) return 0;
    final now = DateTime.now();
    return (now.year - _tanggalLahir!.year) * 12 + (now.month - _tanggalLahir!.month);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _tempatLahirCtrl.dispose();
    _persalinanLainCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggalLahir = picked);
  }

  Future<void> _save() async {
    if (_namaCtrl.text.isEmpty || _tanggalLahir == null ||
        _jenisKelamin == null || _jenisPersalinan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lengkapi semua data anak'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // TODO: wire saveChild()
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(Routes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryContainer, Color(0xFFFFF8FA)],
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        boxShadow: AppShadows.card,
                      ),
                      child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Data Si Kecil', style: AppTypography.headlineMedium),
                        Text(
                          'Isi data anak untuk mulai memantau',
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.child_care_rounded, size: 28, color: AppColors.primary),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.screenPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      label: 'Nama Anak',
                      hint: 'Nama lengkap anak',
                      controller: _namaCtrl,
                      prefixIcon: Icons.child_care_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Date picker custom
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, color: AppColors.textHint, size: 20),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Tanggal Lahir',
                                      style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                                  if (_tanggalLahir != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_tanggalLahir!.day}/${_tanggalLahir!.month}/${_tanggalLahir!.year}  •  $_ageMonths bulan',
                                      style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const Icon(Icons.expand_more_rounded, color: AppColors.textHint, size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    AppPillSelector<String>(
                      label: 'Jenis Kelamin',
                      options: const [
                        PillOption(value: 'L', label: 'Laki-laki', icon: Icons.male_rounded),
                        PillOption(value: 'P', label: 'Perempuan', icon: Icons.female_rounded),
                      ],
                      selected: _jenisKelamin,
                      onChanged: (v) => setState(() => _jenisKelamin = v),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    AppTextField(
                      label: 'Tempat Lahir',
                      hint: 'Kota/kabupaten tempat lahir',
                      controller: _tempatLahirCtrl,
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    AppPillSelector<String>(
                      label: 'Jenis Persalinan',
                      options: const [
                        PillOption(value: 'normal', label: 'Normal'),
                        PillOption(value: 'caesar', label: 'Caesar'),
                        PillOption(value: 'other', label: 'Lainnya'),
                      ],
                      selected: _jenisPersalinan,
                      onChanged: (v) {
                        setState(() {
                          _jenisPersalinan = v;
                          _showPersalinanLain = v == 'other';
                        });
                      },
                    ),

                    // Animasi field lainnya
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      child: _showPersalinanLain
                          ? Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.md),
                              child: AppTextField(
                                label: 'Sebutkan Jenis Persalinan',
                                hint: 'Contoh: Vakum, Forceps...',
                                controller: _persalinanLainCtrl,
                                prefixIcon: Icons.edit_note_rounded,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    AppCheckboxList(
                      label: 'Status Imunisasi',
                      items: _imunisasiItems,
                      selected: _imunisasi,
                      onChanged: (items) => setState(() => _imunisasi = items),
                    ),
                    const SizedBox(height: AppSpacing.xxxl),

                    AppButton.primary(
                      label: 'Simpan Data Anak ✓',
                      onPressed: _save,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
