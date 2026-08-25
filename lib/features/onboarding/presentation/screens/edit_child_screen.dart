import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/data/indonesia_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../providers/onboarding_provider.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../shared/widgets/offline_block_dialog.dart';

class EditChildScreen extends ConsumerStatefulWidget {
  final String childId;

  const EditChildScreen({super.key, required this.childId});

  @override
  ConsumerState<EditChildScreen> createState() => _EditChildScreenState();
}

class _EditChildScreenState extends ConsumerState<EditChildScreen> {
  final _formKey = GlobalKey<FormState>();


  late TextEditingController _nameCtrl;
  late TextEditingController _birthDateCtrl;
  late TextEditingController _persalinanLainCtrl;

  String _selectedGender = 'L';
  String _selectedDeliveryType = 'normal';
  DateTime? _birthDate;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _isCheckingConnection = true;

  Future<ChildModel?>? _childFuture;

  String? _selectedProvince;
  String? _selectedCity;
  String? _selectedDistrictId;
  String? _selectedDistrictName;
  String? _selectedVillageName;

  List<LocationItem> _districtOptions = [];
  List<LocationItem> _villageOptions = [];
  bool _isLoadingLocations = false;

  ChildModel? _currentChild;

  List<String> get _kotaOptions =>
      _selectedProvince == null
          ? []
          : IndonesiaLocations.kotaByProvinsi[_selectedProvince] ?? [];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _birthDateCtrl = TextEditingController();
    _persalinanLainCtrl = TextEditingController();
    _checkInitialConnection();
  }

  Future<void> _checkInitialConnection() async {
    final isOnline = await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Edit Data Anak');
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
    _birthDateCtrl.dispose();
    _persalinanLainCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDistricts(String cityName) async {
    if (_selectedProvince == null) return;
    setState(() {
      _isLoadingLocations = true;
      _selectedDistrictId = null;
      _selectedDistrictName = null;
      _selectedVillageName = null;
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
      _selectedDistrictName = null;
      _selectedVillageName = null;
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
            _selectedDistrictName = match.name;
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
      _selectedVillageName = null;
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
      _selectedVillageName = null;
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
            _selectedVillageName = match.name;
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



  void _initializeWithData(ChildModel child) {
    if (_isInitialized) return;

    _nameCtrl.text = child.name;
    _birthDate = child.birthDate;
    _birthDateCtrl.text = DateFormat('dd/MM/yyyy').format(child.birthDate);
    _selectedGender = child.gender;
    _selectedDeliveryType = child.deliveryType;
    _persalinanLainCtrl.text = child.deliveryTypeOther ?? '';

    _currentChild = child;

    if (child.city != null) {
      _selectedCity = child.city;
      // Try to find province from the city
      if (child.province != null) {
        _selectedProvince = child.province;
      } else {
        for (final entry in IndonesiaLocations.kotaByProvinsi.entries) {
          if (entry.value.contains(child.city)) {
            _selectedProvince = entry.key;
            break;
          }
        }
      }
      if (_selectedCity != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _loadDistrictsAndMatch(
              _selectedCity!,
              targetDistrict: child.district,
              targetVillage: child.village,
            );
          }
        });
      }
    }

    _isInitialized = true;
  }



  Future<void> _selectBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('id', 'ID'),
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

    final isOnline = await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Edit Data Anak');
      }
      return;
    }

    if (_selectedProvince == null ||
        _selectedCity == null ||
        _selectedDistrictName == null ||
        _selectedVillageName == null) {
      _showSnack('Provinsi, Kota, Kecamatan, dan Kelurahan wajib diisi', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid == null) throw Exception('User tidak ditemukan');

      final existingImmunizations = _currentChild?.immunizations ?? [];
      final existingCreatedAt = _currentChild?.createdAt;
      final existingPhotoUrl = _currentChild?.photoUrl;

      final deliveryTypeOther = _selectedDeliveryType == 'other'
          ? _persalinanLainCtrl.text.trim()
          : null;

      final updatedChild = ChildModel(
        id: widget.childId,
        parentUid: uid,
        name: _nameCtrl.text.trim(),
        birthDate: _birthDate!,
        gender: _selectedGender,
        province: _selectedProvince,
        city: _selectedCity,
        district: _selectedDistrictName,
        village: _selectedVillageName,
        deliveryType: _selectedDeliveryType,
        deliveryTypeOther:
            (deliveryTypeOther != null && deliveryTypeOther.isNotEmpty)
            ? deliveryTypeOther
            : null,
        immunizations: existingImmunizations,
        photoUrl: existingPhotoUrl,
        createdAt: existingCreatedAt,
      );

      await ref.read(childNotifierProvider.notifier).updateChild(updatedChild);

      // Hitung ulang seluruh data pertumbuhan anak dengan gender & tanggal lahir terbaru
      await ref
          .read(growthNotifierProvider.notifier)
          .recalculateForChild(uid, updatedChild);

      // Invalidate semua provider terkait agar data langsung sinkron
      ref.invalidate(childDetailProvider(widget.childId));
      ref.invalidate(childrenProvider);
      ref.invalidate(latestGrowthProvider(widget.childId));
      ref.invalidate(growthHistoryProvider(widget.childId));
      ref.invalidate(dashboardSummaryProvider(widget.childId));

      // Re-set selectedChildProvider to ensure downstream screens use the correct child
      ref.read(selectedChildProvider.notifier).state = widget.childId;

      if (mounted) {
        _showSnack('Data anak berhasil diperbarui');
        context.go(Routes.childDashboard(widget.childId));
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
        backgroundColor: isError ? AppColors.error : AppColors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = ref.watch(authStateProvider).value?.uid;
    if (uid == null) {
      return const Scaffold(body: Center(child: Text('User tidak ditemukan')));
    }

    _childFuture ??= ref.read(childNotifierProvider.notifier).getChild(uid, widget.childId);

    return Scaffold(
      backgroundColor: AppColors.formBg,
      appBar: _buildAppBar(),
      body: _isCheckingConnection
          ? _buildEditChildSkeleton()
          : FutureBuilder<ChildModel?>(
        future: _childFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildEditChildSkeleton();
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
                  _buildFormCard(child),
                  const SizedBox(height: 20),

                  _buildSaveButton(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditChildSkeleton() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Form card (Static white background, shadow, border)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.formBorder),
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar profile skeleton (Static outline with shimmering circle inside)
                Center(
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.formFieldBg,
                      border: Border.all(
                        color: AppColors.primary,
                        width: 2.5,
                      ),
                    ),
                    child: Shimmer.fromColors(
                      baseColor: AppColors.skeleton,
                      highlightColor: Colors.white,
                      child: ClipOval(
                        child: Container(
                          color: AppColors.skeleton,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // NAMA ANAK — input text polos
                _buildSkeletonField(label: 'NAMA ANAK'),
                // TANGGAL LAHIR — input dengan icon calendar di kanan
                _buildSkeletonField(
                  label: 'TANGGAL LAHIR',
                  trailingIcon: true,
                ),
                // PROVINSI — dropdown dengan icon di kiri
                _buildSkeletonField(
                  label: 'PROVINSI',
                  leadingIcon: true,
                  dropdown: true,
                ),
                // KOTA — dropdown dengan icon di kiri
                _buildSkeletonField(
                  label: 'KOTA / KABUPATEN',
                  leadingIcon: true,
                  dropdown: true,
                ),
                // KECAMATAN — dropdown dengan icon di kiri
                _buildSkeletonField(
                  label: 'KECAMATAN',
                  leadingIcon: true,
                  dropdown: true,
                ),
                // KELURAHAN — dropdown dengan icon di kiri
                _buildSkeletonField(
                  label: 'KELURAHAN / DESA',
                  leadingIcon: true,
                  dropdown: true,
                ),
                // JENIS KELAMIN — label + 2 pill box dengan icon
                _buildSkeletonSection(
                  label: 'JENIS KELAMIN',
                  children: [
                    _buildSkeletonGenderTile(),
                    const SizedBox(width: 10),
                    _buildSkeletonGenderTile(),
                  ],
                ),
                // JENIS PERSALINAN — label + 3 chip
                _buildSkeletonSection(
                  label: 'JENIS PERSALINAN',
                  children: [
                    _buildSkeletonChip(width: 78),
                    const SizedBox(width: 8),
                    _buildSkeletonChip(width: 78),
                    const SizedBox(width: 8),
                    _buildSkeletonChip(width: 78),
                  ],
                ),
                // Placeholder TextField (untuk opsi "Lainnya")
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Container(
                    width: double.infinity,
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.formFieldBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Shimmer.fromColors(
                        baseColor: AppColors.skeleton,
                        highlightColor: Colors.white,
                        child: Container(
                          width: 160,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.skeleton,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Save button (Static colored button with shimmering text bar inside)
          Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Shimmer.fromColors(
              baseColor: Colors.white.withValues(alpha: 0.3),
              highlightColor: Colors.white.withValues(alpha: 0.6),
              child: Center(
                child: Container(
                  width: 150,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonField({
    required String label,
    bool leadingIcon = false,
    bool trailingIcon = false,
    bool dropdown = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Shimmer.fromColors(
            baseColor: AppColors.skeleton,
            highlightColor: Colors.white,
            child: Container(
              width: 140,
              height: 10,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          // Box input (Static background, shimmering inner elements)
          Container(
            width: double.infinity,
            height: 48,
            padding: EdgeInsets.symmetric(
              horizontal: leadingIcon ? 12 : 16,
            ),
            decoration: BoxDecoration(
              color: AppColors.formFieldBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Shimmer.fromColors(
              baseColor: AppColors.skeleton,
              highlightColor: Colors.white,
              child: Row(
                children: [
                  if (leadingIcon) ...[
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.skeleton,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.skeleton,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  if (trailingIcon) ...[
                    const SizedBox(width: 12),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.skeleton,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ] else if (dropdown) ...[
                    const SizedBox(width: 8),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.skeleton,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonSection({
    required String label,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Shimmer.fromColors(
            baseColor: AppColors.skeleton,
            highlightColor: Colors.white,
            child: Container(
              width: 150,
              height: 10,
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Row(children: children),
        ],
      ),
    );
  }

  Widget _buildSkeletonGenderTile() {
    return Expanded(
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.formFieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.formBorder),
        ),
        child: Shimmer.fromColors(
          baseColor: AppColors.skeleton,
          highlightColor: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.skeleton,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 70,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.skeleton,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonChip({required double width}) {
    return Container(
      width: width,
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.formFieldBg,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.formBorder),
      ),
      child: Shimmer.fromColors(
        baseColor: AppColors.skeleton,
        highlightColor: Colors.white,
        child: Center(
          child: Container(
            width: width * 0.55,
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.skeleton,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => context.canPop() ? context.pop() : context.go(Routes.childDashboard(widget.childId)),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryLight2,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary,
              size: 16,
            ),
          ),
        ),
      ),
      title: Text(
        'Edit Data Anak',
        style: AppTypography.headlineMedium.copyWith(
          color: AppColors.primary,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.formBorder),
      ),
    );
  }

  Widget _buildFormCard(ChildModel child) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.formBorder),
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
          Center(
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.1),
                border: Border.all(
                  color: AppColors.primary,
                  width: 2.5,
                ),
              ),
              child: ClipOval(
                child: AvatarUtils.childAvatar(
                  ageMonths: child.ageMonths,
                  width: 90,
                  height: 90,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _fieldLabel('NAMA ANAK'),
          const SizedBox(height: 7),
          _buildTextField(controller: _nameCtrl, hint: 'Nama lengkap anak'),
          const SizedBox(height: 16),

          _fieldLabel('TANGGAL LAHIR'),
          const SizedBox(height: 7),
          _buildDateField(),
          const SizedBox(height: 16),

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
              _selectedDistrictId = null;
              _selectedDistrictName = null;
              _selectedVillageName = null;
              _districtOptions = [];
              _villageOptions = [];
            }),
          ),
          const SizedBox(height: 16),

          _fieldLabel('KOTA / KABUPATEN'),
          const SizedBox(height: 7),
          _buildDropdown<String>(
            value: _selectedCity,
            hint: 'Pilih Kota/Kabupaten',
            icon: Icons.location_city_outlined,
            items: _kotaOptions,
            onChanged: _selectedProvince == null
                ? null
                : (v) {
                    setState(() {
                      _selectedCity = v;
                    });
                    if (v != null) {
                      _loadDistricts(v);
                    }
                  },
            disabled: _selectedProvince == null,
          ),
          if (_isLoadingLocations)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Shimmer.fromColors(
                baseColor: AppColors.shimmerHighlight,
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
            ),
          if (_selectedCity != null && !_isLoadingLocations) ...[
            const SizedBox(height: 16),
            _fieldLabel('KECAMATAN'),
            const SizedBox(height: 7),
            _buildDropdown<LocationItem>(
              value: _districtOptions.any((d) => d.id == _selectedDistrictId)
                  ? _districtOptions.firstWhere((d) => d.id == _selectedDistrictId)
                  : null,
              hint: 'Pilih Kecamatan',
              icon: Icons.holiday_village_outlined,
              items: _districtOptions,
              itemLabel: (item) => item.name,
              onChanged: (v) {
                setState(() {
                  _selectedDistrictId = v?.id;
                  _selectedDistrictName = v?.name;
                });
                if (v != null) {
                  _loadVillages(v.id);
                }
              },
            ),
          ],
          if (_selectedDistrictId != null && !_isLoadingLocations) ...[
            const SizedBox(height: 16),
            _fieldLabel('KELURAHAN / DESA'),
            const SizedBox(height: 7),
            _buildDropdown<LocationItem>(
              value: _villageOptions.any((v) => v.name == _selectedVillageName)
                  ? _villageOptions.firstWhere((v) => v.name == _selectedVillageName)
                  : null,
              hint: 'Pilih Kelurahan/Desa',
              icon: Icons.home_work_outlined,
              items: _villageOptions,
              itemLabel: (item) => item.name,
              onChanged: (v) {
                setState(() {
                  _selectedVillageName = v?.name;
                });
              },
            ),
          ],
          const SizedBox(height: 16),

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

          _fieldLabel('JENIS PERSALINAN'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _persalinanChip('normal', 'Normal'),
              _persalinanChip('caesar', 'Caesar'),
              _persalinanChip('other', 'Lainnya'),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child:
                _selectedDeliveryType == 'other'
                    ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _buildTextField(
                        controller: _persalinanLainCtrl,
                        hint: 'Contoh: Vakum, Forceps...',
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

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

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: AppColors.textSec,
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
        hintStyle: const TextStyle(fontSize: 14, color: AppColors.textHint2),
        filled: true,
        fillColor: AppColors.formFieldBg,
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
          color: AppColors.formFieldBg,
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
                  color: _birthDate != null ? AppColors.textPrimary : AppColors.textHint2,
                ),
              ),
            ),
            Icon(
              Icons.calendar_month_rounded,
              color: _birthDate != null ? AppColors.primary : AppColors.textHint2,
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
    String Function(T)? itemLabel,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.formFieldBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: disabled ? AppColors.textHint2 : AppColors.primary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: AppColors.textHint2),
          prefixIcon: Icon(icon, color: disabled ? AppColors.textHint2 : AppColors.primary, size: 20),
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
                  child: Text(
                    itemLabel != null ? itemLabel(item) : item.toString(),
                    overflow: TextOverflow.ellipsis,
                  ),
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
          color: selected ? AppColors.primaryMid : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.formBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? AppColors.primary : AppColors.textSec, size: 22),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primary : AppColors.textSec,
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
          color: selected ? AppColors.primaryMid : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.formBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primary : AppColors.textSec,
          ),
        ),
      ),
    );
  }
}

//