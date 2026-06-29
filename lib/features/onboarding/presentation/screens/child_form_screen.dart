import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/data/indonesia_locations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../providers/onboarding_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/location/location_service.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../shared/widgets/offline_block_dialog.dart';
import '../../../../core/notifications/notification_service.dart';

class ChildFormScreen extends ConsumerStatefulWidget {
  const ChildFormScreen({super.key});

  @override
  ConsumerState<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends ConsumerState<ChildFormScreen> {
  bool _isCheckingConnection = true;
  final _namaCtrl = TextEditingController();
  final _persalinanLainCtrl = TextEditingController();

  DateTime? _tanggalLahir;
  String? _jenisKelamin;
  String? _jenisPersalinan;
  final Set<String> _imunisasi = {};

  String? _selectedProvince;
  String? _selectedCity;
  String? _selectedDistrictId;
  String? _selectedDistrictName;
  String? _selectedVillageName;

  List<LocationItem> _districtOptions = [];
  List<LocationItem> _villageOptions = [];
  bool _isLoadingLocations = false;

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
    _checkInitialConnection();
  }

  Future<void> _checkInitialConnection() async {
    final isOnline =
        await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Tambah Data Anak');
      }
    } else {
      if (mounted) {
        setState(() {
          _isCheckingConnection = false;
        });
        _loadParentAddress();
      }
    }
  }

  Future<void> _loadParentAddress() async {
    final parentAsync = ref.read(currentUserProvider);
    final parent = parentAsync.asData?.value;
    if (parent != null && parent.province != null && parent.city != null) {
      setState(() {
        _selectedProvince = parent.province;
        _selectedCity = parent.city;
      });
      _loadDistricts(parent.city!);
    }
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

  @override
  void dispose() {
    _namaCtrl.dispose();
    _persalinanLainCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('id', 'ID'),
      initialDate: DateTime.now(),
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

  Future<void> _save() async {
    final isOnline =
        await ConnectivityService.instance.checkConnectionRealtime();
    if (!isOnline) {
      if (mounted) {
        showOfflineBlockDialog(context, featureName: 'Tambah Data Anak');
      }
      return;
    }

    if (_namaCtrl.text.isEmpty ||
        _tanggalLahir == null ||
        _jenisKelamin == null ||
        _jenisPersalinan == null ||
        _selectedProvince == null ||
        _selectedCity == null ||
        _selectedDistrictName == null ||
        _selectedVillageName == null) {
      _showSnack('Lengkapi semua data anak terlebih dahulu', isError: true);
      return;
    }

    final uid = ref.read(authStateProvider).asData?.value?.uid;
    if (uid == null) {
      _showSnack('User tidak terautentikasi', isError: true);
      return;
    }

    String? photoUrl;

    final child = ChildModel(
      id: '',
      parentUid: uid,
      name: _namaCtrl.text.trim(),
      birthDate: _tanggalLahir!,
      gender: _jenisKelamin!,
      province: _selectedProvince,
      city: _selectedCity,
      district: _selectedDistrictName,
      village: _selectedVillageName,
      createdAt: DateTime.now(),
    );

    final childId = await this.ref
        .read(childNotifierProvider.notifier)
        .addChild(child);

    if (!mounted) return;

    if (childId != null) {
      this.ref.read(selectedChildProvider.notifier).state = childId;
      context.go(Routes.dashboard, extra: {'addedChildName': child.name});
    } else {
      final err = this.ref.read(childNotifierProvider);
      _showSnack(
        err.hasError && err.error != null
            ? cleanErrorMessage(err.error!)
            : 'Gagal menyimpan data anak. Silakan coba lagi.',
        isError: true,
      );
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
    return Scaffold(
      backgroundColor: AppColors.formBg,
      appBar: _buildAppBar(),
      body:
          _isCheckingConnection
              ? _buildSkeleton()
              : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
        'Data Anak',
        style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.formBorder),
      ),
    );
  }

  Widget _buildSkeleton() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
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
                // Photo Picker Skeleton (Static outline with shimmering circle inside)
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppColors.formFieldBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        width: 2.5,
                      ),
                    ),
                    child: Shimmer.fromColors(
                      baseColor: AppColors.skeleton,
                      highlightColor: Colors.white,
                      child: ClipOval(
                        child: Container(color: AppColors.skeleton),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Nama Anak Skeleton
                _buildSkeletonField(label: 'NAMA ANAK'),

                // Tanggal Lahir Skeleton
                _buildSkeletonField(label: 'TANGGAL LAHIR', trailingIcon: true),

                // Jenis Kelamin Skeleton
                _buildSkeletonSection(
                  label: 'JENIS KELAMIN',
                  children: [
                    _buildSkeletonGenderTile(),
                    const SizedBox(width: 10),
                    _buildSkeletonGenderTile(),
                  ],
                ),

                // Tempat Lahir Skeleton (4 Location Fields)
                _buildSkeletonField(
                  label: 'PROVINSI',
                  leadingIcon: true,
                  dropdown: true,
                ),
                _buildSkeletonField(
                  label: 'KOTA / KABUPATEN',
                  leadingIcon: true,
                  dropdown: true,
                ),
                _buildSkeletonField(
                  label: 'KECAMATAN',
                  leadingIcon: true,
                  dropdown: true,
                ),
                _buildSkeletonField(
                  label: 'KELURAHAN / DESA',
                  leadingIcon: true,
                  dropdown: true,
                ),

                // Jenis Persalinan Skeleton
                _buildSkeletonSection(
                  label: 'JENIS PERSALINAN',
                  children: [
                    _buildSkeletonChip(width: 80),
                    const SizedBox(width: 8),
                    _buildSkeletonChip(width: 80),
                    const SizedBox(width: 8),
                    _buildSkeletonChip(width: 80),
                  ],
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Divider(color: AppColors.formBorder, height: 1),
                ),

                // Imunisasi Section Skeleton
                Shimmer.fromColors(
                  baseColor: AppColors.skeleton,
                  highlightColor: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 180,
                        height: 12,
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: AppColors.skeleton,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Container(
                        width: 240,
                        height: 10,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.skeleton,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.05,
                  ),
                  itemCount: 9,
                  itemBuilder: (_, __) => _buildSkeletonImunisasiTile(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Info Card Skeleton (Static green outline with shimmering content)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.greenBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.green.withValues(alpha: 0.2)),
            ),
            child: Shimmer.fromColors(
              baseColor: AppColors.shimmerBase,
              highlightColor: Colors.white,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 150,
                          height: 10,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Submit Button Skeleton (Static colored button with shimmering text bar inside)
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
            padding: EdgeInsets.symmetric(horizontal: leadingIcon ? 12 : 16),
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

  Widget _buildSkeletonImunisasiTile() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.formBorder),
      ),
      child: Shimmer.fromColors(
        baseColor: AppColors.skeleton,
        highlightColor: Colors.white,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 45,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormCard() {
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
            child: Divider(color: AppColors.formBorder, height: 1),
          ),
          _buildImunisasiSection(),
        ],
      ),
    );
  }

  Widget _buildPhotoPicker() {
    return Center(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: AppColors.primaryMid,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
            width: 2.5,
          ),
        ),
        child: ClipOval(
          child: AvatarUtils.childAvatar(ageMonths: 0, width: 88, height: 88),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text.toUpperCase(),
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
          color: AppColors.textHint2,
          fontWeight: FontWeight.w500,
        ),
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return GestureDetector(
      onTap: _pickDate,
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
                _tanggalLahir != null
                    ? _formatDate(_tanggalLahir!)
                    : 'Pilih tanggal lahir',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color:
                      _tanggalLahir != null
                          ? AppColors.textPrimary
                          : AppColors.textHint2,
                ),
              ),
            ),
            Icon(
              Icons.calendar_month_rounded,
              color:
                  _tanggalLahir != null
                      ? AppColors.primary
                      : AppColors.textHint2,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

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
            Icon(
              icon,
              color: selected ? AppColors.primary : AppColors.textSec,
              size: 22,
            ),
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
                  color: selected ? AppColors.primaryMid : Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.formBorder,
                    width: selected ? 1.8 : 1,
                  ),
                ),
                child: Text(
                  o.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.primary : AppColors.textSec,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildLocationDropdowns() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                _selectedDistrictId = null;
                _selectedDistrictName = null;
                _selectedVillageName = null;
                _districtOptions = [];
                _villageOptions = [];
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
          const SizedBox(height: 10),
          _buildStyledDropdown<LocationItem>(
            value:
                _districtOptions.any((d) => d.id == _selectedDistrictId)
                    ? _districtOptions.firstWhere(
                      (d) => d.id == _selectedDistrictId,
                    )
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
          const SizedBox(height: 10),
          _buildStyledDropdown<LocationItem>(
            value:
                _villageOptions.any((v) => v.name == _selectedVillageName)
                    ? _villageOptions.firstWhere(
                      (v) => v.name == _selectedVillageName,
                    )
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
          hintStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textHint2,
          ),
          prefixIcon: Icon(
            icon,
            color: disabled ? AppColors.textHint2 : AppColors.primary,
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
                    child: Text(
                      itemLabel != null ? itemLabel(item) : item.toString(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
        onChanged: onChanged,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget _buildImunisasiSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status Imunisasi Dasar',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Centang vaksinasi yang sudah dilakukan:',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textHint2,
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
                  color: checked ? AppColors.greenBg : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: checked ? AppColors.green : AppColors.formBorder,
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
                        color: checked ? AppColors.green : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color:
                              checked ? AppColors.green : AppColors.formBorder,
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
                        color: checked ? AppColors.green : AppColors.textSec,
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

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.greenBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.green.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.green,
            size: 20,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Data ini digunakan untuk menghitung standar Z-Score sesuai pedoman Kemenkes/WHO.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textGreen,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
