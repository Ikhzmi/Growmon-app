import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/data/indonesia_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/onboarding_provider.dart';

// ── Local colour constants ───────────────────────────────────────────────────
class _C {
  static const bg          = Color(0xFFFFF8FA);
  static const surface     = Color(0xFFFFFFFF);
  static const border      = Color(0xFFF0E2E7);
  static const fieldBg     = Color(0xFFFAF4F6);
  static const primaryMid  = Color(0xFFFFD6DE);
  static const primaryLight = Color(0xFFFFF0F3);
  static const greenBg     = Color(0xFFE6FAF3);
  static const green       = Color(0xFF1B9E6E);
  static const textSec     = Color(0xFF705868);
  static const textHint    = Color(0xFFB09AA4);
}

class EditChildScreen extends ConsumerStatefulWidget {
  final String childId;

  const EditChildScreen({super.key, required this.childId});

  @override
  ConsumerState<EditChildScreen> createState() => _EditChildScreenState();
}

class _EditChildScreenState extends ConsumerState<EditChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameCtrl;
  late TextEditingController _birthDateCtrl;

  String _selectedGender = 'L';
  String _selectedDeliveryType = 'normal';
  DateTime? _birthDate;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isUploadingPhoto = false;
  Future<ChildModel?>? _childFuture;

  String? _selectedProvince;
  String? _selectedCity;

  // Photo state
  File? _photoFile;
  String? _existingPhotoUrl;

  // ── Imunisasi ──
  final Set<String> _immunizations = {};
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
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _birthDateCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _birthDateCtrl.dispose();
    super.dispose();
  }

  void _initializeWithData(ChildModel child) {
    if (_isInitialized) return;

    _nameCtrl.text = child.name;
    _birthDate = child.birthDate;
    _birthDateCtrl.text = DateFormat('dd/MM/yyyy').format(child.birthDate);
    _selectedGender = child.gender;
    _selectedDeliveryType = child.deliveryType;
    _existingPhotoUrl = child.photoUrl;

    // Pre-fill imunisasi dari data yang sudah ada
    _immunizations
      ..clear()
      ..addAll(child.immunizations);

    if (child.birthPlace != null) {
      _selectedCity = child.birthPlace;
      for (final entry in IndonesiaLocations.kotaByProvinsi.entries) {
        if (entry.value.contains(child.birthPlace)) {
          _selectedProvince = entry.key;
          break;
        }
      }
    }

    _isInitialized = true;
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pilih Sumber Foto',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
              ),
              title: const Text('Galeri Foto'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
              ),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked != null) {
        setState(() {
          _photoFile = File(picked.path);
        });
      }
    } catch (e) {
      debugPrint('Photo pick error: $e');
    }
  }

  Future<String?> _uploadPhoto(String childId) async {
    if (_photoFile == null) return null;

    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final ref = FirebaseStorage.instance.ref().child('children_photos/$childId/$ts.jpg');
      final bytes = await _photoFile!.readAsBytes();
      final task = await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await task.ref.getDownloadURL();
    } catch (e) {
      debugPrint('Photo upload failed: $e');
      return null;
    }
  }

  Future<void> _selectBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _birthDateCtrl.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _saveChild() async {
    if (!_formKey.currentState!.validate()) return;
    if (_birthDate == null) {
      _showSnack('Tanggal lahir wajib diisi', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid == null) throw Exception('User tidak ditemukan');

      // Upload photo if new photo selected
      String? photoUrl;
      if (_photoFile != null) {
        setState(() => _isUploadingPhoto = true);
        photoUrl = await _uploadPhoto(widget.childId);
        setState(() => _isUploadingPhoto = false);
      }

      final updatedChild = ChildModel(
        id: widget.childId,
        parentUid: uid,
        name: _nameCtrl.text.trim(),
        birthDate: _birthDate!,
        gender: _selectedGender,
        birthPlace: _selectedCity,
        deliveryType: _selectedDeliveryType,
        immunizations: _immunizations.toList(),
        photoUrl: photoUrl ?? _existingPhotoUrl,
      );

      await ref.read(childNotifierProvider.notifier).updateChild(updatedChild);

      if (mounted) {
        _showSnack('Data anak berhasil diperbarui');
        context.go(Routes.dashboard);
      }
    } catch (e) {
      if (mounted) _showSnack('Gagal memperbarui data anak: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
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

  Future<void> _deleteChild() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Hapus Data Anak?'),
            content: const Text(
              'Semua data terkait anak ini akan dihapus. Tindakan ini tidak dapat dibatalkan.',
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid == null) throw Exception('User tidak ditemukan');

      await ref
          .read(childNotifierProvider.notifier)
          .deleteChild(uid, widget.childId);

      if (mounted) {
        _showSnack('Data anak berhasil dihapus');
        context.go(Routes.dashboard);
      }
    } catch (e) {
      if (mounted) _showSnack('Gagal menghapus data anak: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider).value?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('User tidak ditemukan')));
    }

    _childFuture ??= ref.read(childNotifierProvider.notifier).getChild(uid, widget.childId);

    return Scaffold(
      backgroundColor: _C.bg,
      appBar: _buildAppBar(),
      body: FutureBuilder<ChildModel?>(
        future: _childFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  SkeletonCard(height: 60),
                  SizedBox(height: 16),
                  SkeletonCard(height: 60),
                  SizedBox(height: 16),
                  SkeletonCard(height: 60),
                  SizedBox(height: 16),
                  SkeletonCard(height: 120),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final child = snapshot.data;
          if (child == null) {
            return const Center(child: Text('Data anak tidak ditemukan'));
          }

          _initializeWithData(child);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Form Card ───────────────────────────────────────────────
                  _buildFormCard(),
                  const SizedBox(height: 14),

                  // ── Imunisasi Card ──────────────────────────────────────────
                  _buildImunisasiCard(),
                  const SizedBox(height: 20),

                  // ── Save Button ─────────────────────────────────────────────
                  _buildSaveButton(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── AppBar ───────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => context.go(Routes.dashboard),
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
            child: const Icon(Icons.edit_rounded, color: Colors.white, size: 15),
          ),
          const SizedBox(width: 9),
          Text(
            'Edit Data Anak',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: _isLoading ? null : _deleteChild,
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          tooltip: 'Hapus Anak',
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _C.border),
      ),
    );
  }

  // ── Form Card ────────────────────────────────────────────────────────────────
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
          // Photo picker
          Center(
            child: GestureDetector(
              onTap: _isUploadingPhoto ? null : _pickPhoto,
              child: Stack(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.1),
                      border: Border.all(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: _photoFile != null
                          ? Image.file(
                              _photoFile!,
                              fit: BoxFit.cover,
                              width: 90,
                              height: 90,
                            )
                          : _existingPhotoUrl != null && _existingPhotoUrl!.isNotEmpty
                              ? Image.network(
                                  _existingPhotoUrl!,
                                  fit: BoxFit.cover,
                                  width: 90,
                                  height: 90,
                                  errorBuilder: (context, error, stackTrace) => const Icon(
                                    Icons.child_care_rounded,
                                    size: 40,
                                    color: AppColors.primary,
                                  ),
                                )
                              : const Icon(
                                  Icons.child_care_rounded,
                                  size: 40,
                                  color: AppColors.primary,
                                ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: _isUploadingPhoto
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Ketuk untuk mengubah foto',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Nama
          _fieldLabel('NAMA ANAK'),
          const SizedBox(height: 7),
          _buildTextField(controller: _nameCtrl, hint: 'Nama lengkap anak'),
          const SizedBox(height: 16),

          // Tanggal Lahir
          _fieldLabel('TANGGAL LAHIR'),
          const SizedBox(height: 7),
          _buildDateField(),
          const SizedBox(height: 16),

          // Provinsi
          _fieldLabel('PROVINSI'),
          const SizedBox(height: 7),
          _buildDropdown<String>(
            value: _selectedProvince,
            hint: 'Pilih Provinsi',
            icon: Icons.map_outlined,
            items: IndonesiaLocations.provinsiOptions,
            onChanged: (v) => setState(() {
              _selectedProvince = v;
              _selectedCity = null;
            }),
          ),
          const SizedBox(height: 16),

          // Kota
          _fieldLabel('KOTA / KABUPATEN'),
          const SizedBox(height: 7),
          _buildDropdown<String>(
            value: _selectedCity,
            hint: 'Pilih Kota/Kabupaten',
            icon: Icons.location_city_outlined,
            items: _kotaOptions,
            onChanged: _selectedProvince == null
                ? null
                : (v) => setState(() => _selectedCity = v),
            disabled: _selectedProvince == null,
          ),
          const SizedBox(height: 16),

          // Jenis Kelamin
          _fieldLabel('JENIS KELAMIN'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _genderPill('L', Icons.male_rounded, 'Laki-laki')),
              const SizedBox(width: 10),
              Expanded(child: _genderPill('P', Icons.female_rounded, 'Perempuan')),
            ],
          ),
          const SizedBox(height: 16),

          // Jenis Persalinan
          _fieldLabel('JENIS PERSALINAN'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _persalinanChip('normal', 'Normal'),
              _persalinanChip('caesar', 'Caesar'),
            ],
          ),
        ],
      ),
    );
  }

  // ── Imunisasi Card ───────────────────────────────────────────────────────────
  Widget _buildImunisasiCard() {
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
                child: Text(
                  '${_immunizations.length}/${_imunisasiItems.length}',
                  style: const TextStyle(
                    fontSize: 11,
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
              fontWeight: FontWeight.w500,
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
              final checked = _immunizations.contains(item);
              return GestureDetector(
                onTap: () => setState(() {
                  checked ? _immunizations.remove(item) : _immunizations.add(item);
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: checked ? _C.greenBg : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: checked ? _C.green : _C.border,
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
                          color: checked ? _C.green : Colors.transparent,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: checked ? _C.green : _C.border,
                            width: 2,
                          ),
                        ),
                        child: checked
                            ? const Icon(Icons.check_rounded, color: Colors.white, size: 15)
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: checked ? _C.green : _C.textSec,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Save Button ──────────────────────────────────────────────────────────────
  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveChild,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Simpan Perubahan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────
  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: _C.textSec,
        letterSpacing: 0.7,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: _C.textHint),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      ),
      validator: (v) => (v?.isEmpty ?? true) ? 'Wajib diisi' : null,
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: _selectBirthDate,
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
                _birthDate != null
                    ? DateFormat('dd/MM/yyyy').format(_birthDate!)
                    : 'Pilih tanggal lahir',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _birthDate != null ? AppColors.textPrimary : _C.textHint,
                ),
              ),
            ),
            Icon(
              Icons.calendar_month_rounded,
              color: _birthDate != null ? AppColors.primary : _C.textHint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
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
        initialValue: value,
        isExpanded: true,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: disabled ? _C.textHint : AppColors.primary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: _C.textHint),
          prefixIcon: Icon(icon, color: disabled ? _C.textHint : AppColors.primary, size: 20),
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          filled: false,
        ),
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        items: items
            .map((item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(item.toString()),
                ))
            .toList(),
        onChanged: onChanged,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget _genderPill(String value, IconData icon, String label) {
    final selected = _selectedGender == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = value),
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
            Icon(icon, color: selected ? AppColors.primary : _C.textSec, size: 22),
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

  Widget _persalinanChip(String value, String label) {
    final selected = _selectedDeliveryType == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedDeliveryType = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _C.primaryMid : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.primary : _C.border,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primary : _C.textSec,
          ),
        ),
      ),
    );
  }
}

