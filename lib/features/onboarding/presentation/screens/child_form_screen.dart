import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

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
  String?   _jenisKelamin;   
  String?   _jenisPersalinan; 
  final Set<String> _imunisasi = {};
  bool _isLoading = false;

  static const _imunisasiItems = [
    'BCG', 'DPT 1', 'DPT 2',
    'DPT 3', 'Polio 1', 'Polio 2',
    'Polio 3', 'Polio 4', 'Campak',
  ];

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
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _tanggalLahir = picked);
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _save() async {
    if (_namaCtrl.text.isEmpty ||
        _tanggalLahir == null ||
        _jenisKelamin == null ||
        _jenisPersalinan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lengkapi semua data anak terlebih dahulu'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md)),
        ),
      );
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(Routes.dashboard);
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      // ── AppBar ──────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.primary),
        ),
        title: Row(
          children: [
            const Icon(Icons.child_care_rounded,
                color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Text('Data Anak',
                style: AppTypography.headlineMedium
                    .copyWith(color: AppColors.primary)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Progress Indicator ────────────────────────────────────
                  _buildProgressSection(),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Form Card ─────────────────────────────────────────────
                  _buildFormCard(),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Info Card ─────────────────────────────────────────────
                  _buildInfoCard(),
                  const SizedBox(height: AppSpacing.xxl),

                  // ── Submit Button ─────────────────────────────────────────
                  _buildSubmitButton(),
                  const SizedBox(height: AppSpacing.huge),
                ],
              ),
            ),
          ),
        ],
      ),


    );
  }

  // ── Progress ─────────────────────────────────────────────────────────────────
  Widget _buildProgressSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Identitas Dasar',
                style: AppTypography.labelMedium
                    .copyWith(color: AppColors.textSecondary)),
            Text('1/2',
                style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: 0.5,
            minHeight: 8,
            backgroundColor: const Color(0xFFFFE8EC),
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ],
    );
  }

  // ── Form Card ─────────────────────────────────────────────────────────────────
  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Illustration ──────────────────────────────────────────────────
          _buildIllustration(),
          const SizedBox(height: AppSpacing.xxl),

          // ── Nama Anak ─────────────────────────────────────────────────────
          _buildLabel('Nama Anak'),
          const SizedBox(height: AppSpacing.sm),
          _buildTextField(
            controller: _namaCtrl,
            hint: 'Masukkan nama lengkap',
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Tanggal Lahir ─────────────────────────────────────────────────
          _buildLabel('Tanggal Lahir'),
          const SizedBox(height: AppSpacing.sm),
          _buildDateField(),
          const SizedBox(height: AppSpacing.lg),

          // ── Jenis Kelamin ─────────────────────────────────────────────────
          _buildLabel('Jenis Kelamin'),
          const SizedBox(height: AppSpacing.sm),
          _buildGenderPills(),
          const SizedBox(height: AppSpacing.lg),

          // ── Tempat Lahir ──────────────────────────────────────────────────
          _buildLabel('Tempat Lahir'),
          const SizedBox(height: AppSpacing.sm),
          _buildTextField(
            controller: _tempatLahirCtrl,
            hint: 'Kota atau Kabupaten',
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Jenis Persalinan ──────────────────────────────────────────────
          _buildLabel('Jenis Persalinan'),
          const SizedBox(height: AppSpacing.sm),
          _buildPersalinanChips(),

          // ── Persalinan Lain (conditional) ─────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _jenisPersalinan == 'other'
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: _buildTextField(
                      controller: _persalinanLainCtrl,
                      hint: 'Contoh: Vakum, Forceps...',
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ── Status Imunisasi ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(color: Color(0xFFF5D0DC), height: 1),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text('Status Imunisasi Dasar',
                        style: AppTypography.labelLarge
                            .copyWith(color: AppColors.textPrimary)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD9E1),
                        borderRadius:
                            BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text('Wajib',
                          style: AppTypography.labelSmall.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text('Centang vaksinasi yang sudah dilakukan:',
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.textHint)),
                const SizedBox(height: AppSpacing.md),
                _buildImunisasiGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Illustration ──────────────────────────────────────────────────────────────
  Widget _buildIllustration() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.border.withOpacity(0.5),
          style: BorderStyle.solid,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFFFD9E1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.face_3_rounded,
              color: AppColors.primary,
              size: 42,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Lengkapi profil buah hati Anda',
            style: AppTypography.labelMedium
                .copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  // ── Text field ────────────────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
            AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
        filled: true,
        fillColor: AppColors.surfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          borderSide: const BorderSide(
              color: AppColors.primaryLight, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 14),
      ),
    );
  }

  // ── Date field ────────────────────────────────────────────────────────────────
  Widget _buildDateField() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _tanggalLahir != null
                    ? _formatDate(_tanggalLahir!)
                    : 'Pilih tanggal',
                style: AppTypography.bodyMedium.copyWith(
                    color: _tanggalLahir != null
                        ? AppColors.textPrimary
                        : AppColors.textHint),
              ),
            ),
            Icon(
              Icons.calendar_month_rounded,
              color: _tanggalLahir != null
                  ? AppColors.primary
                  : AppColors.textHint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ── Gender pills ──────────────────────────────────────────────────────────────
  Widget _buildGenderPills() {
    return Row(
      children: [
        Expanded(child: _genderPill('L', Icons.boy_rounded, 'Laki-laki')),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _genderPill('P', Icons.girl_rounded, 'Perempuan')),
      ],
    );
  }

  Widget _genderPill(String value, IconData icon, String label) {
    final selected = _jenisKelamin == value;
    return GestureDetector(
      onTap: () => setState(() => _jenisKelamin = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFD9E1) : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color:
                    selected ? AppColors.primary : AppColors.textSecondary,
                size: 20),
            const SizedBox(width: 6),
            Text(label,
                style: AppTypography.labelLarge.copyWith(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  // ── Persalinan chips ──────────────────────────────────────────────────────────
  Widget _buildPersalinanChips() {
    const options = [
      ('normal', 'Normal'),
      ('caesar', 'Caesar'),
      ('other', 'Lainnya'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) {
        final selected = _jenisPersalinan == o.$1;
        return GestureDetector(
          onTap: () => setState(() => _jenisPersalinan = o.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFFD9E1) : Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Text(o.$2,
                style: AppTypography.labelMedium.copyWith(
                    color: selected
                        ? AppColors.primary
                        : AppColors.textSecondary)),
          ),
        );
      }).toList(),
    );
  }

  // ── Imunisasi grid ────────────────────────────────────────────────────────────
  Widget _buildImunisasiGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: _imunisasiItems.length,
      itemBuilder: (ctx, i) {
        final item = _imunisasiItems[i];
        final checked = _imunisasi.contains(item);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (checked) {
                _imunisasi.remove(item);
              } else {
                _imunisasi.add(item);
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Checkbox visual
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: checked
                        ? const Color(0xFF4CAF50)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: checked
                          ? const Color(0xFF4CAF50)
                          : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: checked
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 14)
                      : null,
                ),
                const SizedBox(height: 6),
                Text(item,
                    style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary)),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Info Card ─────────────────────────────────────────────────────────────────
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer.withOpacity(0.2),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.secondary, size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Data ini digunakan untuk menghitung standar Z-Score sesuai pedoman Kemenkes/WHO.',
              style: AppTypography.bodySmall
                  .copyWith(color: const Color(0xFF007152)),
            ),
          ),
        ],
      ),
    );
  }

  // ── Submit Button ─────────────────────────────────────────────────────────────
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppColors.primary.withOpacity(0.35),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.full)),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Simpan Data Anak',
                      style: AppTypography.headlineSmall
                          .copyWith(color: Colors.white)),
                  const SizedBox(width: 8),
                  const Icon(Icons.check_circle_outline_rounded,
                      color: Colors.white, size: 20),
                ],
              ),
      ),
    );
  }


  Widget _buildLabel(String text) => Text(
        text,
        style: AppTypography.labelLarge
            .copyWith(color: AppColors.textPrimary),
      );
}
