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
  final _namaCtrl = TextEditingController();
  final _umurCtrl = TextEditingController();
  final _sukuCtrl = TextEditingController();

  // Tahap 2
  String? _pendidikan;
  final _pekerjaanCtrl = TextEditingController();
  String? _penghasilan;

  // Tahap 3
  final _alamatCtrl = TextEditingController();
  final _kotaCtrl = TextEditingController();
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
    _namaCtrl.dispose();
    _umurCtrl.dispose();
    _sukuCtrl.dispose();
    _pekerjaanCtrl.dispose();
    _alamatCtrl.dispose();
    _kotaCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentStep < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
      setState(() => _currentStep++);
    }
  }

  void _prevPage() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
      setState(() => _currentStep--);
    }
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(Routes.childForm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F4),
      body: Stack(
        children: [
          // Decorative background
          _BackgroundDecor(),

          SafeArea(
            child: Column(
              children: [
                // ── Header ────────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (_currentStep > 0)
                            GestureDetector(
                              onTap: _prevPage,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.12),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.arrow_back_ios_rounded,
                                    size: 18, color: AppColors.primary),
                              ),
                            )
                          else
                            const SizedBox(width: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Profil Orang Tua',
                                    style: AppTypography.headlineMedium),
                                Text(
                                  'Langkah ${_currentStep + 1} dari 3',
                                  style: AppTypography.bodySmall
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          // Step icon
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: AppColors.primary.withOpacity(0.30),
                                    blurRadius: 10)
                              ],
                            ),
                            child: Icon(
                              _currentStep == 0
                                  ? Icons.person_outline_rounded
                                  : _currentStep == 1
                                      ? Icons.school_outlined
                                      : Icons.location_on_outlined,
                              color: Colors.white,
                              size: 22,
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

                // ── Form pages ────────────────────────────────────────────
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
        ],
      ),
    );
  }

  Widget _buildFormCard(Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 4, bottom: 30),
      child: Column(
        children: [
          _buildFormCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Data Pribadi',
                    style: AppTypography.headlineSmall
                        .copyWith(color: AppColors.primary)),
                Text('Isi informasi dasar Anda',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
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
                const SizedBox(height: AppSpacing.xl),
                AppButton.primary(label: 'Lanjutkan →', onPressed: _nextPage),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 4, bottom: 30),
      child: Column(
        children: [
          _buildFormCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pendidikan & Pekerjaan',
                    style: AppTypography.headlineSmall
                        .copyWith(color: AppColors.primary)),
                Text('Informasi sosial ekonomi',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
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
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                        child: AppButton.outlined(
                            label: '← Kembali', onPressed: _prevPage)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                        child: AppButton.primary(
                            label: 'Lanjut →', onPressed: _nextPage)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 4, bottom: 30),
      child: Column(
        children: [
          _buildFormCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Alamat',
                    style: AppTypography.headlineSmall
                        .copyWith(color: AppColors.primary)),
                Text('Lokasi tempat tinggal Anda',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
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
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                        child: AppButton.outlined(
                            label: '← Kembali', onPressed: _prevPage)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppButton.primary(
                        label: 'Simpan ✓',
                        onPressed: _save,
                        isLoading: _isLoading,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundDecor extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _DecorPainter()),
    );
  }
}

class _DecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = AppColors.primary.withOpacity(0.06);
    canvas.drawCircle(Offset(size.width + 40, -40), 160, paint);
    paint.color = const Color(0xFFFFB3C6).withOpacity(0.20);
    canvas.drawCircle(Offset(-50, size.height * 0.3), 120, paint);
    paint.color = AppColors.primary.withOpacity(0.04);
    canvas.drawCircle(Offset(size.width * 0.6, size.height + 40), 140, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
