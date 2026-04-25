import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_dropdown.dart';
import '../../../../shared/widgets/app_stepper.dart';

class ParentFormScreen extends StatefulWidget {
  const ParentFormScreen({super.key});

  @override
  State<ParentFormScreen> createState() => _ParentFormScreenState();
}

class _ParentFormScreenState extends State<ParentFormScreen> {
  final _pageController = PageController();
  int _currentStep = 0;

  // Tahap 1
  final _namaCtrl  = TextEditingController();
  final _umurCtrl  = TextEditingController();
  final _sukuCtrl  = TextEditingController();

  // Tahap 2
  String? _pendidikan;
  final _pekerjaanCtrl = TextEditingController();
  String? _penghasilan;

  // Tahap 3
  final _alamatCtrl = TextEditingController();
  final _kotaCtrl   = TextEditingController();
  String? _provinsi;

  bool _isLoading = false;

  static const _pendidikanOptions = ['SD', 'SMP', 'SMA/SMK', 'D3', 'S1', 'S2', 'S3'];
  static const _penghasilanOptions = [
    '< Rp 535.547',
    'Rp 535.548 – Rp 1,2 Juta',
    'Rp 1,2 – Rp 3,5 Juta',
    'Rp 3,5 – Rp 15 Juta',
    '> Rp 15 Juta',
  ];
  static const _provinsiOptions = [
    'Aceh', 'Sumatera Utara', 'Sumatera Barat', 'Riau', 'Jambi',
    'Sumatera Selatan', 'Bengkulu', 'Lampung', 'Kepulauan Bangka Belitung',
    'Kepulauan Riau', 'DKI Jakarta', 'Jawa Barat', 'Jawa Tengah',
    'Daerah Istimewa Yogyakarta', 'Jawa Timur', 'Banten', 'Bali',
    'Nusa Tenggara Barat', 'Nusa Tenggara Timur', 'Kalimantan Barat',
    'Kalimantan Tengah', 'Kalimantan Selatan', 'Kalimantan Timur',
    'Kalimantan Utara', 'Sulawesi Utara', 'Sulawesi Tengah',
    'Sulawesi Selatan', 'Sulawesi Tenggara', 'Gorontalo', 'Sulawesi Barat',
    'Maluku', 'Maluku Utara', 'Papua Barat', 'Papua',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _namaCtrl.dispose(); _umurCtrl.dispose(); _sukuCtrl.dispose();
    _pekerjaanCtrl.dispose(); _alamatCtrl.dispose(); _kotaCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    }
  }

  void _prevPage() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    }
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // TODO: wire saveParentProfile()
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(Routes.childForm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      if (_currentStep > 0)
                        GestureDetector(
                          onTap: _prevPage,
                          child: const Icon(Icons.arrow_back_ios_rounded, size: 20),
                        )
                      else
                        const SizedBox(width: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Profil Orang Tua',
                          style: AppTypography.headlineMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppStepper(
                    currentStep: _currentStep,
                    totalSteps: 3,
                    labels: const ['Data Pribadi', 'Pendidikan', 'Alamat'],
                  ),
                ],
              ),
            ),

            // Form pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text('Data Pribadi', style: AppTypography.headlineSmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Nama Lengkap',
            hint: 'Masukkan nama lengkap',
            controller: _namaCtrl,
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Umur (tahun)',
            hint: 'Contoh: 28',
            controller: _umurCtrl,
            prefixIcon: Icons.cake_outlined,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Suku/Etnis',
            hint: 'Contoh: Jawa, Sunda, Batak...',
            controller: _sukuCtrl,
            prefixIcon: Icons.people_outline_rounded,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSpacing.xxxl),
          AppButton.primary(label: 'Lanjutkan →', onPressed: _nextPage),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text('Pendidikan & Pekerjaan', style: AppTypography.headlineSmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.lg),
          AppDropdown<String>(
            label: 'Pendidikan Terakhir',
            items: _pendidikanOptions,
            value: _pendidikan,
            prefixIcon: Icons.school_outlined,
            onChanged: (v) => setState(() => _pendidikan = v),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Pekerjaan',
            hint: 'Contoh: Guru, Karyawan...',
            controller: _pekerjaanCtrl,
            prefixIcon: Icons.work_outline_rounded,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppDropdown<String>(
            label: 'Penghasilan per Bulan',
            items: _penghasilanOptions,
            value: _penghasilan,
            prefixIcon: Icons.account_balance_wallet_outlined,
            onChanged: (v) => setState(() => _penghasilan = v),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Row(
            children: [
              Expanded(child: AppButton.outlined(label: '← Kembali', onPressed: _prevPage)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: AppButton.primary(label: 'Lanjut →', onPressed: _nextPage)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.lg),
          Text('Alamat', style: AppTypography.headlineSmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Alamat Lengkap',
            hint: 'Jl. Mawar No. 12, RT 03/RW 05...',
            controller: _alamatCtrl,
            prefixIcon: Icons.home_outlined,
            maxLines: 3,
            minLines: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Kota/Kabupaten',
            hint: 'Contoh: Yogyakarta',
            controller: _kotaCtrl,
            prefixIcon: Icons.location_city_outlined,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppDropdown<String>(
            label: 'Provinsi',
            items: _provinsiOptions,
            value: _provinsi,
            prefixIcon: Icons.map_outlined,
            onChanged: (v) => setState(() => _provinsi = v),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Row(
            children: [
              Expanded(child: AppButton.outlined(label: '← Kembali', onPressed: _prevPage)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton.primary(
                  label: 'Simpan & Lanjut ✓',
                  onPressed: _save,
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
