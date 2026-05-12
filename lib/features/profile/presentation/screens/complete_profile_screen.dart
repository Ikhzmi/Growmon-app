import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/data/indonesia_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/parent_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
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
  final _educations = ['SD', 'SMP', 'SMA', 'D3', 'S1', 'S2', 'S3'];
  final _occupations = ['PNS', 'Swasta', 'Wiraswasta', 'IRT', 'Lainnya'];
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

  void _populateControllers(ParentModel parent) {
    if (_controllersPopulated) return;

    _nameCtrl.text = parent.fullName;
    _phoneCtrl.text = parent.phone ?? '';
    _ageCtrl.text = parent.age?.toString() ?? '';
    _addressCtrl.text = parent.address ?? '';
    _selectedEthnicity = parent.ethnicity;
    _selectedEducation = parent.education;
    _selectedOccupation = parent.occupation;
    _selectedIncome = parent.incomeRange;
    _selectedCity = parent.city;
    _selectedProvince = parent.province;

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
      );

      await ref
          .read(onboardingNotifierProvider.notifier)
          .saveParentProfile(updatedProfile, step: 3);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil berhasil disimpan'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go(Routes.dashboard);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan profil: $e'),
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
          onPressed: () => context.go(Routes.dashboard),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
        ),
        title: Text(
          'Lengkapi Profil',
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
        loading: () => const Center(child: CircularProgressIndicator()),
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
                  _buildTextField(
                    controller: _nameCtrl,
                    label: 'Nama Lengkap',
                    icon: Icons.person_outline_rounded,
                    validator:
                        (v) => v?.isEmpty ?? true ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildTextField(
                    controller: _phoneCtrl,
                    label: 'No. HP',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator:
                        (v) => v?.isEmpty ?? true ? 'No. HP wajib diisi' : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildTextField(
                    controller: _ageCtrl,
                    label: 'Usia',
                    icon: Icons.cake_outlined,
                    keyboardType: TextInputType.number,
                    suffix: 'tahun',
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
                      child:
                          _isLoading
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                              : Text(
                                'Simpan & Lanjutkan',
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
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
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
    return DropdownButtonFormField<String>(
      value: value,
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
      items:
          items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
      onChanged: onChanged,
    );
  }
}
