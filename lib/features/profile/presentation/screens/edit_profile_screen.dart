import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/data/indonesia_locations.dart';
import '../../../../shared/models/parent_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../core/utils/avatar_utils.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();


  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _addressCtrl;

  String? _selectedEthnicity;
  String? _selectedEducation;
  String? _selectedOccupation;
  String? _selectedIncome;
  String? _selectedCity;
  String? _selectedProvince;

  bool _isLoading = false;
  bool _controllersPopulated = false;




  final _ethnicities = ['Jawa', 'Sunda', 'Batak', 'Minang', 'Bugis', 'Lainnya'];
  final _educations = [
    'Belum tamat SD/Sederajat',
    'SD Sederajat',
    'SMP Sederajat',
    'SMA/SMK Sederajat',
    'D1 Sederajat',
    'D2 Sederajat',
    'D3 Sederajat',
    'S1 Sederajat',
    'S2 Sederajat',
    'S3 Sederajat',
  ];

  // Mapping nilai lama Firestore → nilai dropdown yang benar
  // Mencegah crash DropdownButton saat nilai tidak ada di list items
  static const _educationAliasMap = <String, String>{
    'Belum tamat SD': 'Belum tamat SD/Sederajat',
    'SD': 'SD Sederajat',
    'SMP': 'SMP Sederajat',
    'SMA': 'SMA/SMK Sederajat',
    'SMK': 'SMA/SMK Sederajat',
    'SMA/SMK': 'SMA/SMK Sederajat',
    'D1': 'D1 Sederajat',
    'D2': 'D2 Sederajat',
    'D3': 'D3 Sederajat',
    'S1': 'S1 Sederajat',
    'S2': 'S2 Sederajat',
    'S3': 'S3 Sederajat',
  };
  final _occupations = [
    'Ibu Rumah Tangga (IRT)',
    'PNS / Pegawai Negeri',
    'Guru / Dosen',
    'Dokter / Tenaga Kesehatan',
    'Karyawan Swasta',
    'Wiraswasta / Pengusaha',
    'Pedagang',
    'Petani / Pekebun',
    'Nelayan',
    'Seniman / Pengrajin',
    'Freelancer',
    'Artis / Influencer',
    'Kurator / Content Creator',
    'Beautician / Make Up Artist',
    'Chef / Cook',
    'Lainnya',
  ];
  final _incomes = [
    '< 2 juta',
    '2-5 juta',
    '5-10 juta',
    '10-20 juta',
    '> 20 juta',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _ageCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  /// Normalisasi nilai string dari dropdown, pastikan ada di dalam [validList].
  /// Jika tidak ditemukan (termasuk alias lama), coba map via [aliasMap], lalu return null.
  String? _normalizeValue(
    String? raw,
    List<String> validList, {
    Map<String, String>? aliasMap,
  }) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    if (validList.contains(trimmed)) return trimmed;
    if (aliasMap != null) {
      final mapped = aliasMap[trimmed];
      if (mapped != null && validList.contains(mapped)) return mapped;
    }
    return null; // nilai tidak dikenal → set null agar dropdown tampil kosong (aman)
  }

  void _populateControllers(ParentModel parent) {
    if (_controllersPopulated) return;

    _nameCtrl.text = parent.fullName;
    _phoneCtrl.text = parent.phone;
    _ageCtrl.text = parent.age != null && parent.age! > 0 ? parent.age.toString() : '';
    _addressCtrl.text = parent.address ?? '';


    _selectedEthnicity = _normalizeValue(parent.ethnicity, _ethnicities);
    _selectedEducation = _normalizeValue(
      parent.education,
      _educations,
      aliasMap: _educationAliasMap,
    );
    _selectedOccupation = _normalizeValue(parent.occupation, _occupations);
    _selectedIncome = _normalizeValue(parent.incomeRange, _incomes);

    // Provinsi & kota: validasi setelah list di-load
    final normalizedProvince = _normalizeValue(
      parent.province,
      IndonesiaLocations.provinsiOptions,
    );
    _selectedProvince = normalizedProvince;
    if (normalizedProvince != null) {
      final kotaList =
          IndonesiaLocations.kotaByProvinsi[normalizedProvince] ?? [];
      _selectedCity = _normalizeValue(parent.city, kotaList);
    } else {
      _selectedCity = null;
    }

    _controllersPopulated = true;
  }



  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid == null) throw Exception('User tidak ditemukan');



      final updatedProfile = ParentModel(
        uid: uid,
        fullName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        age: int.tryParse(_ageCtrl.text.trim()),
        ethnicity: _selectedEthnicity,
        education: _selectedEducation,
        occupation: _selectedOccupation,
        incomeRange: _selectedIncome,
        address: _addressCtrl.text.trim(),
        city: _selectedCity,
        province: _selectedProvince,
        photoUrl: null,
      );

      await ref
          .read(onboardingNotifierProvider.notifier)
          .saveParentProfile(updatedProfile, step: 3);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil berhasil diperbarui'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go(Routes.profile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui profil: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final parentAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.go(Routes.profile),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
        ),
        title: Text(
          'Edit Profil',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFCE4EC)),
        ),
      ),
      body: parentAsync.when(
        loading: () => const _EditProfileSkeleton(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (parent) {
          if (parent == null) {
            return const Center(child: Text('Data tidak ditemukan'));
          }

          _populateControllers(parent);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo placeholder
                  Center(
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.1),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2.5,
                        ),
                      ),
                      child: ClipOval(
                        child: AvatarUtils.momAvatar(
                          width: 100,
                          height: 100,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildTextField(
                    controller: _nameCtrl,
                    label: 'Nama Lengkap',
                    icon: Icons.person_outline_rounded,
                    validator: (v) => v?.isEmpty ?? true ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildTextField(
                    controller: _phoneCtrl,
                    label: 'No. HP',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) => v?.isEmpty ?? true ? 'No. HP wajib diisi' : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildTextField(
                    controller: _ageCtrl,
                    label: 'Usia',
                    icon: Icons.cake_outlined,
                    keyboardType: TextInputType.number,
                    suffix: 'tahun',
                    hint: 'Contoh: 28',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildDropdown(
                    label: 'Suku',
                    icon: Icons.groups_outlined,
                    value: _selectedEthnicity,
                    items: _ethnicities,
                    onChanged: (v) => setState(() => _selectedEthnicity = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildDropdown(
                    label: 'Pendidikan',
                    icon: Icons.school_outlined,
                    value: _selectedEducation,
                    items: _educations,
                    onChanged: (v) => setState(() => _selectedEducation = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildDropdown(
                    label: 'Pekerjaan',
                    icon: Icons.work_outline_rounded,
                    value: _selectedOccupation,
                    items: _occupations,
                    onChanged: (v) => setState(() => _selectedOccupation = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildDropdown(
                    label: 'Penghasilan',
                    icon: Icons.attach_money_rounded,
                    value: _selectedIncome,
                    items: _incomes,
                    onChanged: (v) => setState(() => _selectedIncome = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildTextField(
                    controller: _addressCtrl,
                    label: 'Alamat',
                    icon: Icons.home_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildDropdown(
                    label: 'Provinsi',
                    icon: Icons.map_outlined,
                    value: _selectedProvince,
                    items: IndonesiaLocations.provinsiOptions,
                    onChanged: (v) {
                      setState(() {
                        _selectedProvince = v;
                        _selectedCity = null;
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildDropdown(
                    label: 'Kota/Kabupaten',
                    icon: Icons.location_city_outlined,
                    value: _selectedCity,
                    items: _selectedProvince != null
                        ? (IndonesiaLocations.kotaByProvinsi[_selectedProvince] ?? [])
                        : [],
                    onChanged: (v) => setState(() => _selectedCity = v),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Simpan Perubahan',
                              style: AppTypography.headlineSmall.copyWith(
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? suffix,
    int maxLines = 1,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.primary),
        suffixText: suffix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    // Pastikan value valid: jika tidak ada di items, set null
    // (mencegah assertion error Flutter saat nilai Firestore tidak cocok)
    final safeValue = (value != null && items.contains(value)) ? value : null;

    return DropdownButtonFormField<String>(
      initialValue: safeValue,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );
  }
}

// ── Skeleton Loader for Edit Profile ─────────────────────────────────────────
class _EditProfileSkeleton extends StatelessWidget {
  const _EditProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          // Photo picker shimmer
          Center(
            child: Column(
              children: [
                SkeletonAvatar(size: 100),
                SizedBox(height: 12),
                SkeletonText(width: 140),
              ],
            ),
          ),
          SizedBox(height: 32),
          // Form field placeholders
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 80), // Alamat field is taller
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 32),
          // Bottom button
          SkeletonCard(height: 52),
        ],
      ),
    );
  }
}