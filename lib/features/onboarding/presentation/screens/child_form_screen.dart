import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/data/indonesia_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/child_model.dart';
import '../providers/onboarding_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ChildFormScreen extends ConsumerStatefulWidget {
  const ChildFormScreen({super.key});

  @override
  ConsumerState<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends ConsumerState<ChildFormScreen> {
  final _namaCtrl = TextEditingController();
  final _persalinanLainCtrl = TextEditingController();

  DateTime? _tanggalLahir;
  String? _jenisKelamin;
  String? _jenisPersalinan;
  final Set<String> _imunisasi = {};

  // Dropdown untuk tempat lahir
  String? _selectedProvince;
  String? _selectedCity;

  // Foto profil
  File? _photoFile;
  bool _isUploadingPhoto = false;

  static const _imunisasiItems = [
    'BCG',
    'DPT 1',
    'DPT 2',
    'DPT 3',
    'Polio 1',
    'Polio 2',
    'Polio 3',
    'Polio 4',
    'Campak',
  ];

  List<String> get _kotaOptions {
    if (_selectedProvince == null) return [];
    return IndonesiaLocations.kotaByProvinsi[_selectedProvince] ?? [];
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _persalinanLainCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _photoFile = File(picked.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka kamera/galeri: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  child: Text(
                    'Foto Profil Anak',
                    style: AppTypography.headlineSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text('Kamera'),
                  subtitle: const Text('Ambil foto langsung'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickPhoto(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.photo_library_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text('Galeri Foto'),
                  subtitle: const Text('Pilih dari galeri'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickPhoto(ImageSource.gallery);
                  },
                ),
                if (_photoFile != null)
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.error,
                      ),
                    ),
                    title: Text(
                      'Hapus Foto',
                      style: TextStyle(color: AppColors.error),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _photoFile = null);
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder:
          (ctx, child) => Theme(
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
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    // Get parentUid from auth
    final authState = ref.read(authStateProvider);
    final parentUid = authState.asData?.value?.uid;
    if (parentUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('User tidak terautentikasi'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    // Upload foto ke Firebase Storage (jika ada)
    String? photoUrl;
    if (_photoFile != null) {
      setState(() => _isUploadingPhoto = true);
      try {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final storageRef = FirebaseStorage.instance.ref().child(
          'children_photos/$parentUid/$timestamp.jpg',
        );
        final uploadTask = await storageRef.putFile(
          _photoFile!,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        photoUrl = await uploadTask.ref.getDownloadURL();
        debugPrint('✅ Photo uploaded successfully!');
        debugPrint('📸 Photo URL: $photoUrl');
      } catch (e) {
        debugPrint('❌ Photo upload failed: $e');
        // Lanjut simpan tanpa foto
      } finally {
        if (mounted) setState(() => _isUploadingPhoto = false);
      }
    } else {
      debugPrint('ℹ️ No photo selected, skipping upload');
    }

    // Create child model
    final child = ChildModel(
      id: '', // Will be generated by Firestore
      parentUid: parentUid,
      name: _namaCtrl.text.trim(),
      birthDate: _tanggalLahir!,
      gender: _jenisKelamin!,
      birthPlace: _selectedCity,
      deliveryType: _jenisPersalinan!,
      deliveryTypeOther:
          _jenisPersalinan == 'other' ? _persalinanLainCtrl.text.trim() : null,
      immunizations: _imunisasi.toList(),
      photoUrl: photoUrl,
      createdAt: DateTime.now(),
    );

    // Save via provider
    final childId = await ref
        .read(childNotifierProvider.notifier)
        .addChild(child);

    if (!mounted) return;

    if (childId != null) {
      // Set as selected child
      ref.read(selectedChildProvider.notifier).state = childId;

      // Navigate to dashboard
      context.go(Routes.dashboard);
    } else {
      // Show error from provider
      final error = ref.read(childNotifierProvider);
      final errorMsg =
          error.hasError
              ? error.error.toString().replaceAll('Exception: ', '')
              : 'Gagal menyimpan data anak. Silakan coba lagi.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    }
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
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
        ),
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.asset(
                'assets/images/icon.png',
                width: 22,
                height: 22,
                fit: BoxFit.cover,
                errorBuilder:
                    (_, __, ___) => const Icon(
                      Icons.child_care_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Data Anak',
              style: AppTypography.headlineMedium.copyWith(
                color: AppColors.primary,
              ),
            ),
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
            Text(
              'Identitas Dasar',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              '1/2',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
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
          _buildTextField(controller: _namaCtrl, hint: 'Masukkan nama lengkap'),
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
          _buildLocationDropdown(),
          const SizedBox(height: AppSpacing.lg),

          // ── Jenis Persalinan ──────────────────────────────────────────────
          _buildLabel('Jenis Persalinan'),
          const SizedBox(height: AppSpacing.sm),
          _buildPersalinanChips(),

          // ── Persalinan Lain (conditional) ─────────────────────────────────
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child:
                _jenisPersalinan == 'other'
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
                    Text(
                      'Status Imunisasi Dasar',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD9E1),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        'Wajib',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  'Centang vaksinasi yang sudah dilakukan:',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _buildImunisasiGrid(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Illustration (Photo Picker) ────────────────────────────────────────────────
  Widget _buildIllustration() {
    return GestureDetector(
      onTap: _showPhotoOptions,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.5),
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Avatar
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD9E1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child:
                      _photoFile != null
                          ? ClipOval(
                            child: Image.file(
                              _photoFile!,
                              width: 84,
                              height: 84,
                              fit: BoxFit.cover,
                            ),
                          )
                          : _isUploadingPhoto
                          ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.primary,
                            ),
                          )
                          : const Icon(
                            Icons.face_3_rounded,
                            color: AppColors.primary,
                            size: 42,
                          ),
                ),
                // Camera badge
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _photoFile != null
                  ? 'Tap untuk ganti foto'
                  : 'Tap untuk tambah foto (opsional)',
              style: AppTypography.labelSmall.copyWith(
                color:
                    _photoFile != null
                        ? AppColors.primary
                        : AppColors.textSecondary,
              ),
            ),
          ],
        ),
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
        hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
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
          borderSide: const BorderSide(color: AppColors.primaryLight, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  // ── Date field ────────────────────────────────────────────────────────────────
  Widget _buildDateField() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                  color:
                      _tanggalLahir != null
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                ),
              ),
            ),
            Icon(
              Icons.calendar_month_rounded,
              color:
                  _tanggalLahir != null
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
            Icon(
              icon,
              color: selected ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelLarge.copyWith(
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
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
      children:
          options.map((o) {
            final selected = _jenisPersalinan == o.$1;
            return GestureDetector(
              onTap: () => setState(() => _jenisPersalinan = o.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFFFFD9E1) : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Text(
                  o.$2,
                  style: AppTypography.labelMedium.copyWith(
                    color:
                        selected ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  // ── Location Dropdown (Provinsi & Kota) ────────────────────────────────────────
  Widget _buildLocationDropdown() {
    return Column(
      children: [
        // Dropdown Provinsi
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedProvince,
            decoration: InputDecoration(
              hintText: 'Pilih Provinsi',
              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
              prefixIcon: const Icon(Icons.map_outlined, color: AppColors.primary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            items: IndonesiaLocations.provinsiOptions
                .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                .toList(),
            onChanged: (v) {
              setState(() {
                _selectedProvince = v;
                _selectedCity = null; // Reset kota saat provinsi berubah
              });
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Dropdown Kota
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedCity,
            decoration: InputDecoration(
              hintText: _selectedProvince == null ? 'Pilih Kota/Kabupaten' : 'Pilih Kota/Kabupaten',
              hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
              prefixIcon: Icon(
                Icons.location_city_outlined,
                color: _selectedProvince == null ? AppColors.textHint : AppColors.primary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.xl),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            items: _kotaOptions
                .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                .toList(),
            onChanged: _selectedProvince == null
                ? null
                : (v) => setState(() => _selectedCity = v),
          ),
        ),
      ],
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
                    color:
                        checked ? const Color(0xFF4CAF50) : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color:
                          checked ? const Color(0xFF4CAF50) : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child:
                      checked
                          ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 14,
                          )
                          : null,
                ),
                const SizedBox(height: 6),
                Text(
                  item,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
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
        color: AppColors.secondaryContainer.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.secondary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Data ini digunakan untuk menghitung standar Z-Score sesuai pedoman Kemenkes/WHO.',
              style: AppTypography.bodySmall.copyWith(
                color: const Color(0xFF007152),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Submit Button ─────────────────────────────────────────────────────────────
  Widget _buildSubmitButton() {
    // Watch child notifier state for loading
    final childState = ref.watch(childNotifierProvider);
    final isLoading = childState.isLoading;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppColors.primary.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
        ),
        child:
            isLoading
                ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Simpan Data Anak',
                      style: AppTypography.headlineSmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: AppTypography.labelLarge.copyWith(color: AppColors.textPrimary),
  );
}
