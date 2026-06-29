import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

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
import '../../../../core/network/connectivity_service.dart';
import '../../../../shared/widgets/offline_block_dialog.dart';
import '../../../../core/location/location_service.dart';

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
  bool _isCheckingConnection = true;

  String? _selectedKecamatan;
  String? _selectedKelurahan;
  String? _selectedDistrictId;

  List<LocationItem> _districtOptions = [];
  List<LocationItem> _villageOptions = [];
  bool _isLoadingLocations = false;

  LocationItem? get selectedDistrictItem {
    if (_selectedKecamatan == null) return null;
    for (final option in _districtOptions) {
      if (option.name.toUpperCase() == _selectedKecamatan!.toUpperCase()) return option;
    }
    return null;
  }

  LocationItem? get selectedVillageItem {
    if (_selectedKelurahan == null) return null;
    for (final option in _villageOptions) {
      if (option.name.toUpperCase() == _selectedKelurahan!.toUpperCase()) return option;
    }
    return null;
  }

  Future<void> _loadDistricts(String cityName) async {
    if (_selectedProvince == null) return;
    setState(() {
      _isLoadingLocations = true;
      _selectedDistrictId = null;
      _selectedKecamatan = null;
      _selectedKelurahan = null;
      _districtOptions = [];
      _villageOptions = [];
    });
    try {
      var list = await LocationService.instance.getCachedDistricts(cityName);
      if (list.isEmpty && ConnectivityService.instance.currentStatus) {
        await LocationService.instance.preCacheLocationsForCity(
          provinceName: _selectedProvince!,
          cityName: cityName,
        );
        list = await LocationService.instance.getCachedDistricts(cityName);
      }
      if (!mounted) return;
      setState(() {
        _districtOptions = list;
      });
    } catch (e) {
      debugPrint('Error loading districts: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocations = false;
        });
      }
    }
  }

  Future<void> _loadDistrictsAndMatch(String cityName, {String? targetDistrict, String? targetVillage}) async {
    if (_selectedProvince == null) return;
    setState(() {
      _isLoadingLocations = true;
      _selectedDistrictId = null;
      _selectedKecamatan = null;
      _selectedKelurahan = null;
      _districtOptions = [];
      _villageOptions = [];
    });
    try {
      var list = await LocationService.instance.getCachedDistricts(cityName);
      if (list.isEmpty && ConnectivityService.instance.currentStatus) {
        await LocationService.instance.preCacheLocationsForCity(
          provinceName: _selectedProvince!,
          cityName: cityName,
        );
        list = await LocationService.instance.getCachedDistricts(cityName);
      }
      if (!mounted) return;
      setState(() {
        _districtOptions = list;
      });

      if (targetDistrict != null && list.isNotEmpty) {
        final match = list.firstWhere(
          (d) => d.name.toUpperCase() == targetDistrict.toUpperCase(),
          orElse: () => LocationItem(id: '', name: ''),
        );
        if (match.id.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _selectedDistrictId = match.id;
            _selectedKecamatan = match.name;
          });
          await _loadVillagesAndMatch(match.id, targetVillage: targetVillage);
        }
      }
    } catch (e) {
      debugPrint('Error loading districts: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocations = false;
        });
      }
    }
  }

  Future<void> _loadVillages(String districtId) async {
    setState(() {
      _isLoadingLocations = true;
      _selectedKelurahan = null;
      _villageOptions = [];
    });
    try {
      final list = await LocationService.instance.getCachedVillages(districtId);
      if (!mounted) return;
      setState(() {
        _villageOptions = list;
      });
    } catch (e) {
      debugPrint('Error loading villages: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocations = false;
        });
      }
    }
  }

  Future<void> _loadVillagesAndMatch(String districtId, {String? targetVillage}) async {
    setState(() {
      _isLoadingLocations = true;
      _selectedKelurahan = null;
      _villageOptions = [];
    });
    try {
      final list = await LocationService.instance.getCachedVillages(districtId);
      if (!mounted) return;
      setState(() {
        _villageOptions = list;
      });

      if (targetVillage != null && list.isNotEmpty) {
        final match = list.firstWhere(
          (v) => v.name.toUpperCase() == targetVillage.toUpperCase(),
          orElse: () => LocationItem(id: '', name: ''),
        );
        if (match.id.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _selectedKelurahan = match.name;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading villages: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocations = false;
        });
      }
    }
  }




  final _ethnicities = [
    'Aceh',
    'Ambon / Maluku',
    'Arab',
    'Bali',
    'Banjar',
    'Batak',
    'Betawi',
    'Bugis',
    'Dayak',
    'Flores / NTT',
    'India',
    'Jawa',
    'Madura',
    'Makassar',
    'Melayu',
    'Minahasa / Manado',
    'Minang / Minangkabau',
    'Papua / Melanesia',
    'Sasak',
    'Sunda',
    'Tionghoa',
    'Toraja',
    'Lainnya',
  ];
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

  static const _ethnicityAliasMap = <String, String>{
    'Minang': 'Minang / Minangkabau',
    'Minangkabau': 'Minang / Minangkabau',
    'Manado': 'Minahasa / Manado',
    'Minahasa': 'Minahasa / Manado',
    'Ambon': 'Ambon / Maluku',
    'Maluku': 'Ambon / Maluku',
    'Papua': 'Papua / Melanesia',
    'Flores': 'Flores / NTT',
    'NTT': 'Flores / NTT',
  };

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
    '< Rp 535.547',
    'Rp 535.548 – Rp 1,2 Juta',
    'Rp 1,2 – Rp 3,5 Juta',
    'Rp 3,5 – Rp 15 Juta',
    '> Rp 15 Juta',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _phoneCtrl = TextEditingController();
    _ageCtrl = TextEditingController();
    _addressCtrl = TextEditingController();
    _checkInitialConnection();
  }

  Future<void> _checkInitialConnection() async {
    final isOnline = await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Edit Profil');
      }
    } else {
      if (mounted) {
        setState(() {
          _isCheckingConnection = false;
        });
      }
    }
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
    return null;
  }

  void _populateControllers(ParentModel parent) {
    if (_controllersPopulated) return;

    _nameCtrl.text = parent.fullName;
    _phoneCtrl.text = parent.phone;
    _ageCtrl.text = parent.age != null && parent.age! > 0 ? parent.age.toString() : '';
    _addressCtrl.text = parent.address ?? '';


    _selectedEthnicity = _normalizeValue(
      parent.ethnicity,
      _ethnicities,
      aliasMap: _ethnicityAliasMap,
    );
    _selectedEducation = _normalizeValue(
      parent.education,
      _educations,
      aliasMap: _educationAliasMap,
    );
    _selectedOccupation = _normalizeValue(parent.occupation, _occupations);
    _selectedIncome = _normalizeValue(
      parent.incomeRange,
      _incomes,
    );

    final normalizedProvince = _normalizeValue(
      parent.province,
      IndonesiaLocations.provinsiOptions,
    );
    _selectedProvince = normalizedProvince;
    _selectedKecamatan = parent.district;
    _selectedKelurahan = parent.village;
    if (normalizedProvince != null) {
      final kotaList =
          IndonesiaLocations.kotaByProvinsi[normalizedProvince] ?? [];
      _selectedCity = _normalizeValue(parent.city, kotaList);
      if (_selectedCity != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _loadDistrictsAndMatch(
              _selectedCity!,
              targetDistrict: parent.district,
              targetVillage: parent.village,
            );
          }
        });
      }
    } else {
      _selectedCity = null;
    }

    _controllersPopulated = true;
  }



  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final isOnline = await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Edit Profil');
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid == null) throw Exception('User tidak ditemukan');



      final currentParent = ref.read(currentUserProvider).value;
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
        district: _selectedKecamatan,
        village: _selectedKelurahan,
        photoUrl: currentParent?.photoUrl,
      );

      await ref
          .read(onboardingNotifierProvider.notifier)
          .saveParentProfile(updatedProfile, step: 3);

      ref.invalidate(currentUserProvider);
      ref.invalidate(onboardingCompleteProvider);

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
            content: Text('Gagal memperbarui profil. Silakan coba lagi.'),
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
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
      body: _isCheckingConnection
          ? const _EditProfileSkeleton()
          : parentAsync.when(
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
                        child: parent.photoUrl != null && parent.photoUrl!.isNotEmpty
                            ? Image.network(
                                parent.photoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    AvatarUtils.momAvatar(
                                  width: 100,
                                  height: 100,
                                ),
                              )
                            : AvatarUtils.momAvatar(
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
                        _selectedKecamatan = null;
                        _selectedKelurahan = null;
                        _districtOptions = [];
                        _villageOptions = [];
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
                    onChanged: (v) {
                      setState(() {
                        _selectedCity = v;
                      });
                      if (v != null) {
                        _loadDistricts(v);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (_selectedCity == null)
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_city_outlined,
                            color: AppColors.textHint.withValues(alpha: 0.5),
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Pilih kota/kabupaten terlebih dahulu',
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.textHint,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (_isLoadingLocations)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Shimmer.fromColors(
                        baseColor: const Color(0xFFE8D0DC),
                        highlightColor: Colors.white,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    _buildLocationDropdown(
                      label: 'Kecamatan',
                      icon: Icons.map_outlined,
                      value: selectedDistrictItem,
                      items: _districtOptions,
                      onChanged: (v) {
                        setState(() {
                          _selectedKecamatan = v?.name;
                          _selectedDistrictId = v?.id;
                          _selectedKelurahan = null;
                          _villageOptions = [];
                        });
                        if (v != null) {
                          _loadVillages(v.id);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (_selectedKecamatan == null)
                      Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_city_outlined,
                              color: AppColors.textHint.withValues(alpha: 0.5),
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Pilih kecamatan terlebih dahulu',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textHint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      _buildLocationDropdown(
                        label: 'Kelurahan/Desa',
                        icon: Icons.home_outlined,
                        value: selectedVillageItem,
                        items: _villageOptions,
                        onChanged: (v) {
                          setState(() {
                            _selectedKelurahan = v?.name;
                          });
                        },
                      ),
                  ],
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
    final safeValue = (value != null && items.contains(value)) ? value : null;

    return DropdownButtonFormField<String>(
      value: safeValue,
      isExpanded: true,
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
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(
                  item,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildLocationDropdown({
    required String label,
    required IconData icon,
    required LocationItem? value,
    required List<LocationItem> items,
    required void Function(LocationItem?) onChanged,
  }) {
    final safeValue = (value != null && items.any((item) => item.name == value.name)) 
        ? items.firstWhere((item) => item.name == value.name) 
        : null;

    return DropdownButtonFormField<LocationItem>(
      value: safeValue,
      isExpanded: true,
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
          .map((item) => DropdownMenuItem<LocationItem>(
                value: item,
                child: Text(
                  item.name,
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
      validator: (v) => v == null ? '$label wajib dipilih' : null,
    );
  }
}

class _EditProfileSkeleton extends StatelessWidget {
  const _EditProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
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
          SkeletonCard(height: 80),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 20),
          SkeletonCard(height: 56),
          SizedBox(height: 32),
          SkeletonCard(height: 52),
        ],
      ),
    );
  }
}