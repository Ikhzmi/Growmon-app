import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/data/indonesia_locations.dart';
import '../../../../core/location/location_service.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_dropdown.dart';
import '../../../../shared/widgets/app_stepper.dart';
import '../../../../shared/models/parent_model.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../shared/widgets/offline_block_dialog.dart';
import '../../../../shared/widgets/skeleton_loader.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = true;

  final _namaCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _umurCtrl = TextEditingController();
  String? _suku;

  String? _pendidikan;
  String? _pekerjaan;
  String? _penghasilan;

  final _alamatCtrl = TextEditingController();
  String? _provinsi;
  String? _kota;
  String? _kecamatan;
  String? _kelurahan;
  String? _selectedDistrictId;

  List<LocationItem> _districtOptions = [];
  List<LocationItem> _villageOptions = [];
  bool _isLoadingLocations = false;

  LocationItem? get selectedDistrictItem {
    if (_kecamatan == null) return null;
    for (final option in _districtOptions) {
      if (option.name.toUpperCase() == _kecamatan!.toUpperCase()) return option;
    }
    return null;
  }

  LocationItem? get selectedVillageItem {
    if (_kelurahan == null) return null;
    for (final option in _villageOptions) {
      if (option.name.toUpperCase() == _kelurahan!.toUpperCase()) return option;
    }
    return null;
  }

  Future<void> _loadDistricts(String cityName) async {
    if (_provinsi == null) return;
    setState(() {
      _isLoadingLocations = true;
      _selectedDistrictId = null;
      _kecamatan = null;
      _kelurahan = null;
      _districtOptions = [];
      _villageOptions = [];
    });
    try {
      var list = await LocationService.instance.getCachedDistricts(cityName);
      if (list.isEmpty && ConnectivityService.instance.currentStatus) {
        await LocationService.instance.preCacheLocationsForCity(
          provinceName: _provinsi!,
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

  Future<void> _loadDistrictsAndMatch(
    String cityName, {
    String? targetDistrict,
    String? targetVillage,
  }) async {
    if (_provinsi == null) return;
    setState(() {
      _isLoadingLocations = true;
      _selectedDistrictId = null;
      _kecamatan = null;
      _kelurahan = null;
      _districtOptions = [];
      _villageOptions = [];
    });
    try {
      var list = await LocationService.instance.getCachedDistricts(cityName);
      if (list.isEmpty && ConnectivityService.instance.currentStatus) {
        await LocationService.instance.preCacheLocationsForCity(
          provinceName: _provinsi!,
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
            _kecamatan = match.name;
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
      _kelurahan = null;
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

  Future<void> _loadVillagesAndMatch(
    String districtId, {
    String? targetVillage,
  }) async {
    setState(() {
      _isLoadingLocations = true;
      _kelurahan = null;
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
            _kelurahan = match.name;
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

  static const _sukuOptions = [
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
  static const _pekerjaanOptions = [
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
  static const _pendidikanOptions = [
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
  static const _penghasilanOptions = [
    '< Rp 535.547',
    'Rp 535.548 – Rp 1,2 Juta',
    'Rp 1,2 – Rp 3,5 Juta',
    'Rp 3,5 – Rp 15 Juta',
    '> Rp 15 Juta',
  ];

  @override
  void initState() {
    super.initState();
    _checkInitialConnection();
  }

  Future<void> _checkInitialConnection() async {
    final isOnline = await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Lengkapi Profil');
      }
    } else {
      _loadExistingData();
    }
  }

  Future<void> _loadExistingData() async {
    final currentUserAsync = ref.read(currentUserProvider);

    currentUserAsync.whenData((currentUser) {
      if (currentUser != null && currentUser.fullName.isNotEmpty && mounted) {
        setState(() {
          _namaCtrl.text = currentUser.fullName;
          _hpCtrl.text = currentUser.phone;
          final age = currentUser.age;
          _umurCtrl.text = (age != null && age > 0) ? age.toString() : '';
          final rawSuku = currentUser.ethnicity;
          _suku =
              rawSuku != null
                  ? (_sukuOptions.contains(rawSuku)
                      ? rawSuku
                      : _ethnicityAliasMap[rawSuku])
                  : null;
          _pendidikan = currentUser.education;
          _pekerjaan =
              (_pekerjaanOptions.contains(currentUser.occupation))
                  ? currentUser.occupation
                  : null;
          _penghasilan = currentUser.incomeRange;
          _alamatCtrl.text = currentUser.address ?? '';
          _provinsi = currentUser.province;
          _kota = currentUser.city;
          _kecamatan = currentUser.kecamatan;
          _kelurahan = currentUser.kelurahan;
          _isLoading = false;
        });
        if (currentUser.city != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _loadDistrictsAndMatch(
                currentUser.city!,
                targetDistrict: currentUser.kecamatan,
                targetVillage: currentUser.kelurahan,
              );
            }
          });
        }
      } else if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });

    if (currentUserAsync.isLoading && mounted) {}
  }

  @override
  void dispose() {
    _pageController.dispose();
    _namaCtrl.dispose();
    _hpCtrl.dispose();
    _umurCtrl.dispose();
    _alamatCtrl.dispose();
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
    final isOnline = await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Lengkapi Profil');
      }
      return;
    }
    if (_namaCtrl.text.isEmpty ||
        _hpCtrl.text.isEmpty ||
        _umurCtrl.text.isEmpty ||
        _suku == null ||
        _pendidikan == null ||
        _pekerjaan == null ||
        _penghasilan == null ||
        _alamatCtrl.text.isEmpty ||
        _kota == null ||
        _provinsi == null ||
        _kecamatan == null ||
        _kelurahan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Semua field harus diisi'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    final uid = ref.read(onboardingNotifierProvider.notifier).uid;
    if (uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('User tidak terautentikasi'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final profile = ParentModel(
      uid: uid,
      fullName: _namaCtrl.text.trim(),
      phone: _hpCtrl.text.trim(),
      age: int.tryParse(_umurCtrl.text) ?? 0,
      ethnicity: _suku,
      education: _pendidikan!,
      occupation: _pekerjaan!,
      incomeRange: _penghasilan!,
      address: _alamatCtrl.text.trim(),
      city: _kota!,
      province: _provinsi!,
      kecamatan: _kecamatan,
      kelurahan: _kelurahan,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final success = await ref
        .read(onboardingNotifierProvider.notifier)
        .saveStep(profile, step: 3);

    if (!mounted) return;

    if (success) {
      ref.invalidate(currentUserProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profil berhasil disimpan'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      context.go(Routes.dashboard, extra: {'profileCompleted': true});
    } else {
      final error = ref.read(onboardingNotifierProvider);
      final errorMsg =
          error.hasError && error.error != null
              ? cleanErrorMessage(error.error!)
              : 'Gagal menyimpan data. Silakan coba lagi.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const _CompleteProfileSkeleton();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F4),
      body: Stack(
        children: [
          _BackgroundDecor(),
          SafeArea(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => context.go(Routes.dashboard),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.12,
                                    ),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Lengkapi Profil',
                                  style: AppTypography.headlineMedium,
                                ),
                                Text(
                                  'Langkah ${_currentStep + 1} dari 3',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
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
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [_buildStep1(), _buildStep2(), _buildStep3()],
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
      margin: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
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
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          _buildFormCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Data Pribadi',
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Isi informasi dasar Anda',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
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
                  label: 'No. HP',
                  hint: 'Contoh: 081234567890',
                  controller: _hpCtrl,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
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
                AppDropdown<String>(
                  label: 'Suku/Etnis',
                  items: _sukuOptions,
                  value: _suku,
                  prefixIcon: Icons.people_outline_rounded,
                  onChanged: (v) => setState(() => _suku = v),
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
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          _buildFormCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pendidikan & Pekerjaan',
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Informasi sosial ekonomi',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDropdown<String>(
                  label: 'Pendidikan Terakhir',
                  items: _pendidikanOptions,
                  value: _pendidikan,
                  prefixIcon: Icons.school_outlined,
                  onChanged: (v) => setState(() => _pendidikan = v),
                ),
                const SizedBox(height: AppSpacing.md),
                AppDropdown<String>(
                  label: 'Pekerjaan',
                  items: _pekerjaanOptions,
                  value: _pekerjaan,
                  prefixIcon: Icons.work_outline_rounded,
                  onChanged: (v) => setState(() => _pekerjaan = v),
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
                        label: '← Kembali',
                        onPressed: _prevPage,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppButton.primary(
                        label: 'Lanjut →',
                        onPressed: _nextPage,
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

  Widget _buildStep3() {
    final availableCities =
        _provinsi != null
            ? (IndonesiaLocations.kotaByProvinsi[_provinsi!] ?? [])
            : <String>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          _buildFormCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alamat',
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Lokasi tempat tinggal Anda',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDropdown<String>(
                  label: 'Provinsi',
                  items: IndonesiaLocations.provinsiOptions,
                  value: _provinsi,
                  prefixIcon: Icons.map_outlined,
                  onChanged: (v) {
                    setState(() {
                      _provinsi = v;
                      _kota = null;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                if (_provinsi == null)
                  Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppRadius.md),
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
                            'Pilih provinsi terlebih dahulu',
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.textHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  AppDropdown<String>(
                    label: 'Kota/Kabupaten',
                    items: availableCities,
                    value: _kota,
                    prefixIcon: Icons.location_city_outlined,
                    onChanged: (v) {
                      setState(() {
                        _kota = v;
                      });
                      _loadDistricts(v);
                    },
                  ),
                const SizedBox(height: AppSpacing.md),
                if (_kota == null)
                  Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(AppRadius.md),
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
                  AppDropdown<LocationItem>(
                    label: 'Kecamatan',
                    items: _districtOptions,
                    value: selectedDistrictItem,
                    itemLabel: (item) => item.name,
                    prefixIcon: Icons.map_outlined,
                    onChanged: (v) {
                      setState(() {
                        _kecamatan = v.name;
                        _selectedDistrictId = v.id;
                        _kelurahan = null;
                        _villageOptions = [];
                      });
                      _loadVillages(v.id);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (_kecamatan == null)
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(AppRadius.md),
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
                    AppDropdown<LocationItem>(
                      label: 'Kelurahan/Desa',
                      items: _villageOptions,
                      value: selectedVillageItem,
                      itemLabel: (item) => item.name,
                      prefixIcon: Icons.home_outlined,
                      onChanged: (v) {
                        setState(() {
                          _kelurahan = v.name;
                        });
                      },
                    ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Alamat Lengkap',
                  hint: 'Jl. Mawar No. 12, RT 03/RW 05...',
                  controller: _alamatCtrl,
                  prefixIcon: Icons.home_outlined,
                  maxLines: 3,
                  minLines: 3,
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: AppButton.outlined(
                        label: '← Kembali',
                        onPressed: _prevPage,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final onboardingState = ref.watch(
                            onboardingNotifierProvider,
                          );
                          final isLoading = onboardingState.isLoading;
                          return AppButton.primary(
                            label: 'Simpan ✓',
                            onPressed: isLoading ? null : _save,
                            isLoading: isLoading,
                          );
                        },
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

class _CompleteProfileSkeleton extends StatelessWidget {
  const _CompleteProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F4),
      body: Stack(
        children: [
          SizedBox.expand(
            child: CustomPaint(painter: _DecorPainter()),
          ),
          SafeArea(
            child: Shimmer.fromColors(
              baseColor: const Color(0xFFE8D0DC),
              highlightColor: Colors.white,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 140,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 100,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        children: [
                          _buildSkeletonCard(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 120,
            height: 18,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 180,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 56,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            height: 52,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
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
    return SizedBox.expand(child: CustomPaint(painter: _DecorPainter()));
  }
}

class _DecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = AppColors.primary.withValues(alpha: 0.06);
    canvas.drawCircle(Offset(size.width + 40, -40), 160, paint);
    paint.color = const Color(0xFFFFB3C6).withValues(alpha: 0.20);
    canvas.drawCircle(Offset(-50, size.height * 0.3), 120, paint);
    paint.color = AppColors.primary.withValues(alpha: 0.04);
    canvas.drawCircle(Offset(size.width * 0.6, size.height + 40), 140, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
