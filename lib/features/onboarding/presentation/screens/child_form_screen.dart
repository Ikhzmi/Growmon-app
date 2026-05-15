import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

// ─────────────────────────────────────────────────────────────────────────────
// Warna & constants lokal (selaras dengan tema app)
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const primaryLight = Color(0xFFFFF0F3);
  static const primaryMid = Color(0xFFFFD6DE);
  static const bg = Color(0xFFFFF8FA);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFF0E2E7);
  static const fieldBg = Color(0xFFFAF4F6);
  static const greenBg = Color(0xFFE6FAF3);
  static const green = Color(0xFF1B9E6E);
  static const textSec = Color(0xFF705868);
  static const textHint = Color(0xFFB09AA4);
  static const checkedGreen = Color(0xFF1B9E6E);
}

// ─────────────────────────────────────────────────────────────────────────────
// ChildFormScreen
// ─────────────────────────────────────────────────────────────────────────────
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

  String? _selectedProvince;
  String? _selectedCity;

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

  List<String> get _kotaOptions =>
      _selectedProvince == null
          ? []
          : IndonesiaLocations.kotaByProvinsi[_selectedProvince] ?? [];

  @override
  void dispose() {
    _namaCtrl.dispose();
    _persalinanLainCtrl.dispose();
    super.dispose();
  }

  // ── Photo ───────────────────────────────────────────────────────────────────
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
      if (mounted) _showSnack('Gagal membuka kamera/galeri: $e', isError: true);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Container(
                  margin: const EdgeInsets.only(top: 10, bottom: 6),
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _C.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Text(
                    'Foto Profil Anak',
                    style: AppTypography.headlineSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Divider(height: 1, color: _C.border),
                _photoSheetTile(
                  ctx: ctx,
                  icon: Icons.camera_alt_rounded,
                  title: 'Kamera',
                  subtitle: 'Ambil foto langsung',
                  onTap: () => _pickPhoto(ImageSource.camera),
                ),
                _photoSheetTile(
                  ctx: ctx,
                  icon: Icons.photo_library_rounded,
                  title: 'Galeri Foto',
                  subtitle: 'Pilih dari galeri',
                  onTap: () => _pickPhoto(ImageSource.gallery),
                ),
                if (_photoFile != null)
                  _photoSheetTile(
                    ctx: ctx,
                    icon: Icons.delete_outline_rounded,
                    title: 'Hapus Foto',
                    subtitle: 'Kembali ke ilustrasi default',
                    iconColor: AppColors.error,
                    titleColor: AppColors.error,
                    onTap: () => setState(() => _photoFile = null),
                  ),
                const SizedBox(height: 10),
              ],
            ),
          ),
    );
  }

  Widget _photoSheetTile({
    required BuildContext ctx,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color:
              iconColor != null
                  ? AppColors.error.withValues(alpha: 0.08)
                  : _C.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: titleColor ?? AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: _C.textHint),
      ),
      onTap: () {
        Navigator.pop(ctx);
        onTap();
      },
    );
  }

  // ── Date ────────────────────────────────────────────────────────────────────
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
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  // ── Save ────────────────────────────────────────────────────────────────────
  Future<void> _save() async {
    if (_namaCtrl.text.isEmpty ||
        _tanggalLahir == null ||
        _jenisKelamin == null ||
        _jenisPersalinan == null) {
      _showSnack('Lengkapi semua data anak terlebih dahulu', isError: true);
      return;
    }

    final uid = ref.read(authStateProvider).asData?.value?.uid;
    if (uid == null) {
      _showSnack('User tidak terautentikasi', isError: true);
      return;
    }

    String? photoUrl;
    if (_photoFile != null) {
      setState(() => _isUploadingPhoto = true);
      try {
        final ts = DateTime.now().millisecondsSinceEpoch;
        final ref = FirebaseStorage.instance.ref().child(
          'children_photos/$uid/$ts.jpg',
        );
        final task = await ref.putFile(
          _photoFile!,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        photoUrl = await task.ref.getDownloadURL();
      } catch (e) {
        debugPrint('Photo upload failed: $e');
      } finally {
        if (mounted) setState(() => _isUploadingPhoto = false);
      }
    }

    final child = ChildModel(
      id: '',
      parentUid: uid,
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

    final childId = await this.ref
        .read(childNotifierProvider.notifier)
        .addChild(child);

    if (!mounted) return;

    if (childId != null) {
      this.ref.read(selectedChildProvider.notifier).state = childId;
      context.go(Routes.dashboard);
    } else {
      final err = this.ref.read(childNotifierProvider);
      _showSnack(
        err.hasError
            ? err.error.toString().replaceAll('Exception: ', '')
            : 'Gagal menyimpan data anak. Silakan coba lagi.',
        isError: true,
      );
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : _C.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProgress(),
            const SizedBox(height: 20),
            _buildFormCard(),
            const SizedBox(height: 14),
            _buildInfoCard(),
            const SizedBox(height: 20),
            _buildSubmitButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            decoration: BoxDecoration(
              color: _C.primaryLight,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF8FA8), AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.favorite_rounded,
              color: Colors.white,
              size: 15,
            ),
          ),
          const SizedBox(width: 9),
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
        child: Container(height: 1, color: _C.border),
      ),
    );
  }

  // ── Progress bar ────────────────────────────────────────────────────────────
  Widget _buildProgress() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Identitas Dasar',
              style: AppTypography.labelMedium.copyWith(color: _C.textSec),
            ),
            Text(
              '1 / 2',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: 0.5,
            minHeight: 7,
            backgroundColor: _C.primaryMid,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ],
    );
  }

  // ── Form card ───────────────────────────────────────────────────────────────
  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPhotoPicker(),
          const SizedBox(height: 20),

          _buildFieldLabel('Nama Anak'),
          const SizedBox(height: 7),
          _buildTextField(controller: _namaCtrl, hint: 'Masukkan nama lengkap'),
          const SizedBox(height: 16),

          _buildFieldLabel('Tanggal Lahir'),
          const SizedBox(height: 7),
          _buildDateField(),
          const SizedBox(height: 16),

          _buildFieldLabel('Jenis Kelamin'),
          const SizedBox(height: 7),
          _buildGenderPills(),
          const SizedBox(height: 16),

          _buildFieldLabel('Tempat Lahir'),
          const SizedBox(height: 7),
          _buildLocationDropdowns(),
          const SizedBox(height: 16),

          _buildFieldLabel('Jenis Persalinan'),
          const SizedBox(height: 7),
          _buildPersalinanChips(),

          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child:
                _jenisPersalinan == 'other'
                    ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _buildTextField(
                        controller: _persalinanLainCtrl,
                        hint: 'Contoh: Vakum, Forceps...',
                      ),
                    )
                    : const SizedBox.shrink(),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(color: _C.border, height: 1),
          ),
          _buildImunisasiSection(),
        ],
      ),
    );
  }

  // ── Photo picker ────────────────────────────────────────────────────────────
  Widget _buildPhotoPicker() {
    return GestureDetector(
      onTap: _showPhotoOptions,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: _C.primaryLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _C.primaryMid,
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Avatar circle
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: _C.primaryMid,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      width: 2.5,
                    ),
                  ),
                  child:
                      _photoFile != null
                          ? ClipOval(
                            child: Image.file(
                              _photoFile!,
                              width: 88,
                              height: 88,
                              fit: BoxFit.cover,
                            ),
                          )
                          : _isUploadingPhoto
                          ? const Padding(
                            padding: EdgeInsets.all(26),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.primary,
                            ),
                          )
                          : ClipOval(
                            child: _ChildAvatarSvg(
                              gender: _jenisKelamin,
                              size: 88,
                            ),
                          ),
                ),
                // Camera badge
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _photoFile != null
                  ? 'Tap untuk ganti foto'
                  : 'Tap untuk tambah foto (opsional)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _photoFile != null ? AppColors.primary : _C.textSec,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Field label ─────────────────────────────────────────────────────────────
  Widget _buildFieldLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: _C.textSec,
        letterSpacing: 0.7,
      ),
    );
  }

  // ── Text field ──────────────────────────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 14,
          color: _C.textHint,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: _C.fieldBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
      ),
    );
  }

  // ── Date field ──────────────────────────────────────────────────────────────
  Widget _buildDateField() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: _C.fieldBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _tanggalLahir != null
                    ? _formatDate(_tanggalLahir!)
                    : 'Pilih tanggal lahir',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color:
                      _tanggalLahir != null
                          ? AppColors.textPrimary
                          : _C.textHint,
                ),
              ),
            ),
            Icon(
              Icons.calendar_month_rounded,
              color: _tanggalLahir != null ? AppColors.primary : _C.textHint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ── Gender pills ────────────────────────────────────────────────────────────
  Widget _buildGenderPills() {
    return Row(
      children: [
        Expanded(child: _genderPill('L', Icons.male_rounded, 'Laki-laki')),
        const SizedBox(width: 10),
        Expanded(child: _genderPill('P', Icons.female_rounded, 'Perempuan')),
      ],
    );
  }

  Widget _genderPill(String value, IconData icon, String label) {
    final selected = _jenisKelamin == value;
    return GestureDetector(
      onTap:
          () => setState(() {
            _jenisKelamin = value;
          }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _C.primaryMid : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : _C.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primary : _C.textSec,
              size: 22,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primary : _C.textSec,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Persalinan chips ────────────────────────────────────────────────────────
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
                  horizontal: 18,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? _C.primaryMid : Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: selected ? AppColors.primary : _C.border,
                    width: selected ? 1.8 : 1,
                  ),
                ),
                child: Text(
                  o.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.primary : _C.textSec,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  // ── Location dropdowns ──────────────────────────────────────────────────────
  Widget _buildLocationDropdowns() {
    return Column(
      children: [
        _buildStyledDropdown<String>(
          value: _selectedProvince,
          hint: 'Pilih Provinsi',
          icon: Icons.map_outlined,
          items: IndonesiaLocations.provinsiOptions,
          onChanged:
              (v) => setState(() {
                _selectedProvince = v;
                _selectedCity = null;
              }),
        ),
        const SizedBox(height: 10),
        _buildStyledDropdown<String>(
          value: _selectedCity,
          hint: 'Pilih Kota/Kabupaten',
          icon: Icons.location_city_outlined,
          items: _kotaOptions,
          onChanged:
              _selectedProvince == null
                  ? null
                  : (v) => setState(() => _selectedCity = v),
          disabled: _selectedProvince == null,
        ),
      ],
    );
  }

  Widget _buildStyledDropdown<T>({
    required T? value,
    required String hint,
    required IconData icon,
    required List<T> items,
    required void Function(T?)? onChanged,
    bool disabled = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _C.fieldBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: disabled ? _C.textHint : AppColors.primary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _C.textHint,
          ),
          prefixIcon: Icon(
            icon,
            color: disabled ? _C.textHint : AppColors.primary,
            size: 20,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 13,
          ),
          filled: false,
        ),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        items:
            items
                .map(
                  (item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(item.toString()),
                  ),
                )
                .toList(),
        onChanged: onChanged,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  // ── Imunisasi ───────────────────────────────────────────────────────────────
  Widget _buildImunisasiSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Status Imunisasi Dasar',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: _C.primaryMid,
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Text(
                'Opsional',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Centang vaksinasi yang sudah dilakukan:',
          style: TextStyle(
            fontSize: 12,
            color: _C.textHint,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.05,
          ),
          itemCount: _imunisasiItems.length,
          itemBuilder: (_, i) {
            final item = _imunisasiItems[i];
            final checked = _imunisasi.contains(item);
            return GestureDetector(
              onTap:
                  () => setState(() {
                    checked ? _imunisasi.remove(item) : _imunisasi.add(item);
                  }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: checked ? _C.greenBg : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: checked ? _C.checkedGreen : _C.border,
                    width: checked ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: checked ? _C.checkedGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: checked ? _C.checkedGreen : _C.border,
                          width: 2,
                        ),
                      ),
                      child:
                          checked
                              ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 15,
                              )
                              : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: checked ? _C.checkedGreen : _C.textSec,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ── Info card ───────────────────────────────────────────────────────────────
  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.greenBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _C.green.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: _C.green, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Data ini digunakan untuk menghitung standar Z-Score sesuai pedoman Kemenkes/WHO.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0D6E4A),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Submit button ───────────────────────────────────────────────────────────
  Widget _buildSubmitButton() {
    final isLoading = ref.watch(childNotifierProvider).isLoading;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: AppColors.primary.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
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
                : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Simpan Data Anak',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ChildAvatarSvg — Ilustrasi anak profesional dengan CustomPainter
// gender: 'L' = laki-laki (rambut pendek, baju biru), 'P' = perempuan (rambut pita, baju pink)
// ─────────────────────────────────────────────────────────────────────────────
class _ChildAvatarSvg extends StatelessWidget {
  final String? gender;
  final double size;

  const _ChildAvatarSvg({this.gender, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ChildAvatarPainter(gender: gender),
        size: Size(size, size),
      ),
    );
  }
}

class _ChildAvatarPainter extends CustomPainter {
  final String? gender;

  const _ChildAvatarPainter({this.gender});

  bool get _isFemale => gender == 'P';

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 88;

    // ── Warna ──
    final skinColor = const Color(0xFFFFCDD8);
    final skinDark = const Color(0xFFFFBCCA);
    final hairColor =
        _isFemale ? const Color(0xFF5D3317) : const Color(0xFF3E2210);
    final shirtColor =
        _isFemale ? const Color(0xFFE8436A) : const Color(0xFF2979E8);
    final shirtLight =
        _isFemale ? const Color(0xFFFF8FA8) : const Color(0xFF66A3FF);
    final cheekColor = const Color(0xFFFF9DB0).withValues(alpha: 0.55);
    final lipColor = const Color(0xFFC0546A);
    final eyeColor = const Color(0xFF2A1506);
    final white = Colors.white;

    void drawCircle(Offset c, double r, Color color) {
      canvas.drawCircle(c, r, Paint()..color = color);
    }

    void drawOval(Rect rect, Color color) {
      canvas.drawOval(rect, Paint()..color = color);
    }

    // ── Body / shirt ──────────────────────────────────────────────────────────
    final bodyPaint =
        Paint()
          ..shader = LinearGradient(
            colors: [shirtLight, shirtColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(
            Rect.fromLTWH(
              cx - 20 * scale,
              cy + 14 * scale,
              40 * scale,
              24 * scale,
            ),
          );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + 26 * scale),
          width: 44 * scale,
          height: 26 * scale,
        ),
        const Radius.circular(12),
      ),
      bodyPaint,
    );

    // Collar V-shape
    final collarPath =
        Path()
          ..moveTo(cx - 5 * scale, cy + 14 * scale)
          ..lineTo(cx, cy + 19 * scale)
          ..lineTo(cx + 5 * scale, cy + 14 * scale);
    canvas.drawPath(
      collarPath,
      Paint()
        ..color = white.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * scale
        ..strokeCap = StrokeCap.round,
    );

    // Neck
    drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + 11 * scale),
        width: 10 * scale,
        height: 9 * scale,
      ),
      skinDark,
    );

    // ── Ears ──────────────────────────────────────────────────────────────────
    drawOval(
      Rect.fromCenter(
        center: Offset(cx - 14.5 * scale, cy - 3 * scale),
        width: 5 * scale,
        height: 7 * scale,
      ),
      skinDark,
    );
    drawOval(
      Rect.fromCenter(
        center: Offset(cx + 14.5 * scale, cy - 3 * scale),
        width: 5 * scale,
        height: 7 * scale,
      ),
      skinDark,
    );

    // ── Head ──────────────────────────────────────────────────────────────────
    drawCircle(Offset(cx, cy - 2 * scale), 15 * scale, skinColor);

    // ── Hair ──────────────────────────────────────────────────────────────────
    if (_isFemale) {
      // Rambut panjang perempuan
      final hairPaint = Paint()..color = hairColor;

      // Bagian atas kepala
      final hairPath =
          Path()..addOval(
            Rect.fromCenter(
              center: Offset(cx, cy - 7 * scale),
              width: 30 * scale,
              height: 17 * scale,
            ),
          );
      canvas.drawPath(hairPath, hairPaint);

      // Sisi kanan
      drawOval(
        Rect.fromCenter(
          center: Offset(cx + 14 * scale, cy + 4 * scale),
          width: 7 * scale,
          height: 18 * scale,
        ),
        hairColor,
      );
      // Sisi kiri
      drawOval(
        Rect.fromCenter(
          center: Offset(cx - 14 * scale, cy + 4 * scale),
          width: 7 * scale,
          height: 18 * scale,
        ),
        hairColor,
      );

      // Pita rambut (bow)
      final bowPaint = Paint()..color = const Color(0xFFFF4D79);
      // Kiri bow
      final leftBow =
          Path()
            ..moveTo(cx - 3 * scale, cy - 16 * scale)
            ..quadraticBezierTo(
              cx - 10 * scale,
              cy - 22 * scale,
              cx - 7 * scale,
              cy - 14 * scale,
            )
            ..quadraticBezierTo(
              cx - 10 * scale,
              cy - 20 * scale,
              cx - 3 * scale,
              cy - 16 * scale,
            );
      canvas.drawPath(leftBow, bowPaint);
      // Kanan bow
      final rightBow =
          Path()
            ..moveTo(cx + 3 * scale, cy - 16 * scale)
            ..quadraticBezierTo(
              cx + 10 * scale,
              cy - 22 * scale,
              cx + 7 * scale,
              cy - 14 * scale,
            )
            ..quadraticBezierTo(
              cx + 10 * scale,
              cy - 20 * scale,
              cx + 3 * scale,
              cy - 16 * scale,
            );
      canvas.drawPath(rightBow, bowPaint);
      // Knot tengah
      drawCircle(
        Offset(cx, cy - 16 * scale),
        2.5 * scale,
        const Color(0xFFFF4D79),
      );
    } else {
      // Rambut pendek laki-laki
      final hairPath =
          Path()..addOval(
            Rect.fromCenter(
              center: Offset(cx, cy - 8 * scale),
              width: 28 * scale,
              height: 15 * scale,
            ),
          );
      canvas.drawPath(hairPath, Paint()..color = hairColor);

      // Sideburns
      drawOval(
        Rect.fromCenter(
          center: Offset(cx - 13 * scale, cy - 3 * scale),
          width: 5 * scale,
          height: 8 * scale,
        ),
        hairColor,
      );
      drawOval(
        Rect.fromCenter(
          center: Offset(cx + 13 * scale, cy - 3 * scale),
          width: 5 * scale,
          height: 8 * scale,
        ),
        hairColor,
      );
    }

    // ── Eyebrows ──────────────────────────────────────────────────────────────
    final browPaint =
        Paint()
          ..color = hairColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4 * scale
          ..strokeCap = StrokeCap.round;
    // Left brow
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx - 5.5 * scale, cy - 7 * scale),
        width: 8 * scale,
        height: 4 * scale,
      ),
      3.4,
      2.6,
      false,
      browPaint,
    );
    // Right brow
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx + 5.5 * scale, cy - 7 * scale),
        width: 8 * scale,
        height: 4 * scale,
      ),
      3.4,
      2.6,
      false,
      browPaint,
    );

    // ── Eyes ──────────────────────────────────────────────────────────────────
    // Whites
    drawOval(
      Rect.fromCenter(
        center: Offset(cx - 5.5 * scale, cy - 3.5 * scale),
        width: 6.5 * scale,
        height: 7 * scale,
      ),
      white,
    );
    drawOval(
      Rect.fromCenter(
        center: Offset(cx + 5.5 * scale, cy - 3.5 * scale),
        width: 6.5 * scale,
        height: 7 * scale,
      ),
      white,
    );
    // Pupils
    drawCircle(Offset(cx - 5.5 * scale, cy - 3 * scale), 2.4 * scale, eyeColor);
    drawCircle(Offset(cx + 5.5 * scale, cy - 3 * scale), 2.4 * scale, eyeColor);
    // Shine
    drawCircle(Offset(cx - 4.6 * scale, cy - 4.2 * scale), 0.9 * scale, white);
    drawCircle(Offset(cx + 6.4 * scale, cy - 4.2 * scale), 0.9 * scale, white);

    // ── Cheeks ────────────────────────────────────────────────────────────────
    drawOval(
      Rect.fromCenter(
        center: Offset(cx - 11 * scale, cy + 1 * scale),
        width: 8 * scale,
        height: 5 * scale,
      ),
      cheekColor,
    );
    drawOval(
      Rect.fromCenter(
        center: Offset(cx + 11 * scale, cy + 1 * scale),
        width: 8 * scale,
        height: 5 * scale,
      ),
      cheekColor,
    );

    // ── Nose ──────────────────────────────────────────────────────────────────
    canvas.drawPath(
      Path()
        ..moveTo(cx - 2 * scale, cy + 2 * scale)
        ..quadraticBezierTo(
          cx,
          cy + 4.5 * scale,
          cx + 2 * scale,
          cy + 2 * scale,
        ),
      Paint()
        ..color = skinDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 * scale
        ..strokeCap = StrokeCap.round,
    );

    // ── Smile ─────────────────────────────────────────────────────────────────
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, cy + 3.5 * scale),
        width: 10 * scale,
        height: 6 * scale,
      ),
      0.3,
      2.5,
      false,
      Paint()
        ..color = lipColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * scale
        ..strokeCap = StrokeCap.round,
    );

    // Dimples
    drawCircle(
      Offset(cx - 7 * scale, cy + 5.5 * scale),
      1 * scale,
      cheekColor.withValues(alpha: 0.8),
    );
    drawCircle(
      Offset(cx + 7 * scale, cy + 5.5 * scale),
      1 * scale,
      cheekColor.withValues(alpha: 0.8),
    );
  }

  @override
  bool shouldRepaint(_ChildAvatarPainter old) => old.gender != gender;
}
