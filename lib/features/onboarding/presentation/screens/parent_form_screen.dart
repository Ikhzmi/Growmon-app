import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/app_dropdown.dart';
import '../../../../shared/widgets/app_stepper.dart';
import '../../../../shared/models/parent_model.dart';
import '../providers/onboarding_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ParentFormScreen extends ConsumerStatefulWidget {
  const ParentFormScreen({super.key});

  @override
  ConsumerState<ParentFormScreen> createState() => _ParentFormScreenState();
}

class _ParentFormScreenState extends ConsumerState<ParentFormScreen> {
  final _pageController = PageController();
  int _currentStep = 0;
  bool _isLoading = true;
  bool _isEditMode = false;

  // Tahap 1
  final _namaCtrl = TextEditingController();
  final _umurCtrl = TextEditingController();
  final _sukuCtrl = TextEditingController();

  // Tahap 2
  String? _pendidikan;
  final _pekerjaanCtrl = TextEditingController();
  String? _penghasilan;

  // Tahap 3
  final _alamatCtrl = TextEditingController();
  String? _provinsi;
  String? _kota;

  static const _pendidikanOptions = [
    'SD',
    'SMP',
    'SMA/SMK',
    'D3',
    'S1',
    'S2',
    'S3',
  ];
  static const _penghasilanOptions = [
    '< Rp 535.547',
    'Rp 535.548 – Rp 1,2 Juta',
    'Rp 1,2 – Rp 3,5 Juta',
    'Rp 3,5 – Rp 15 Juta',
    '> Rp 15 Juta',
  ];
  static const _provinsiOptions = [
    'Aceh',
    'Sumatera Utara',
    'Sumatera Barat',
    'Riau',
    'Jambi',
    'Sumatera Selatan',
    'Bengkulu',
    'Lampung',
    'Kepulauan Bangka Belitung',
    'Kepulauan Riau',
    'DKI Jakarta',
    'Jawa Barat',
    'Jawa Tengah',
    'Daerah Istimewa Yogyakarta',
    'Jawa Timur',
    'Banten',
    'Bali',
    'Nusa Tenggara Barat',
    'Nusa Tenggara Timur',
    'Kalimantan Barat',
    'Kalimantan Tengah',
    'Kalimantan Selatan',
    'Kalimantan Timur',
    'Kalimantan Utara',
    'Sulawesi Utara',
    'Sulawesi Tengah',
    'Sulawesi Selatan',
    'Sulawesi Tenggara',
    'Gorontalo',
    'Sulawesi Barat',
    'Maluku',
    'Maluku Utara',
    'Papua Barat',
    'Papua',
  ];

  // Mapping provinsi ke kota/kabupaten
  static const Map<String, List<String>> _kotaByProvinsi = {
    'Aceh': [
      'Banda Aceh',
      'Sabang',
      'Langsa',
      'Lhokseumawe',
      'Subulussalam',
      'Aceh Besar',
      'Aceh Barat',
      'Aceh Selatan',
      'Aceh Timur',
      'Aceh Utara',
    ],
    'Sumatera Utara': [
      'Medan',
      'Binjai',
      'Pematangsiantar',
      'Tebing Tinggi',
      'Tanjungbalai',
      'Deli Serdang',
      'Karo',
      'Langkat',
      'Simalungun',
      'Asahan',
    ],
    'Sumatera Barat': [
      'Padang',
      'Bukittinggi',
      'Payakumbuh',
      'Solok',
      'Padang Panjang',
      'Agam',
      'Pasaman',
      'Tanah Datar',
      'Lima Puluh Kota',
      'Sijunjung',
    ],
    'Riau': [
      'Pekanbaru',
      'Dumai',
      'Bengkalis',
      'Indragiri Hilir',
      'Kampar',
      'Pelalawan',
      'Rokan Hilir',
      'Rokan Hulu',
      'Siak',
      'Kuantan Singingi',
    ],
    'Jambi': [
      'Jambi',
      'Sungai Penuh',
      'Batang Hari',
      'Bungo',
      'Kerinci',
      'Merangin',
      'Muaro Jambi',
      'Sarolangun',
      'Tanjung Jabung Barat',
      'Tanjung Jabung Timur',
    ],
    'Sumatera Selatan': [
      'Palembang',
      'Prabumulih',
      'Lubuklinggau',
      'Pagar Alam',
      'Banyuasin',
      'Empat Lawang',
      'Lahat',
      'Muara Enim',
      'Musi Banyuasin',
      'Ogan Ilir',
    ],
    'Bengkulu': [
      'Bengkulu',
      'Bengkulu Selatan',
      'Bengkulu Tengah',
      'Bengkulu Utara',
      'Kaur',
      'Kepahiang',
      'Lebong',
      'Mukomuko',
      'Rejang Lebong',
      'Seluma',
    ],
    'Lampung': [
      'Bandar Lampung',
      'Metro',
      'Lampung Barat',
      'Lampung Selatan',
      'Lampung Tengah',
      'Lampung Timur',
      'Lampung Utara',
      'Pesawaran',
      'Pringsewu',
      'Tanggamus',
    ],
    'Kepulauan Bangka Belitung': [
      'Pangkal Pinang',
      'Bangka',
      'Bangka Barat',
      'Bangka Selatan',
      'Bangka Tengah',
      'Belitung',
      'Belitung Timur',
    ],
    'Kepulauan Riau': [
      'Batam',
      'Tanjung Pinang',
      'Bintan',
      'Karimun',
      'Kepulauan Anambas',
      'Lingga',
      'Natuna',
    ],
    'DKI Jakarta': [
      'Jakarta Pusat',
      'Jakarta Utara',
      'Jakarta Barat',
      'Jakarta Selatan',
      'Jakarta Timur',
      'Kepulauan Seribu',
    ],
    'Jawa Barat': [
      'Bandung',
      'Bekasi',
      'Bogor',
      'Cimahi',
      'Cirebon',
      'Depok',
      'Sukabumi',
      'Tasikmalaya',
      'Banjar',
      'Bandung Barat',
      'Cianjur',
      'Garut',
      'Indramayu',
      'Karawang',
      'Kuningan',
      'Majalengka',
      'Pangandaran',
      'Purwakarta',
      'Subang',
      'Sumedang',
    ],
    'Jawa Tengah': [
      'Semarang',
      'Surakarta',
      'Magelang',
      'Pekalongan',
      'Salatiga',
      'Tegal',
      'Banyumas',
      'Batang',
      'Blora',
      'Boyolali',
      'Brebes',
      'Cilacap',
      'Demak',
      'Grobogan',
      'Jepara',
      'Karanganyar',
      'Kebumen',
      'Kendal',
      'Klaten',
      'Kudus',
    ],
    'Daerah Istimewa Yogyakarta': [
      'Yogyakarta',
      'Bantul',
      'Gunung Kidul',
      'Kulon Progo',
      'Sleman',
    ],
    'Jawa Timur': [
      'Surabaya',
      'Malang',
      'Kediri',
      'Blitar',
      'Madiun',
      'Mojokerto',
      'Pasuruan',
      'Probolinggo',
      'Batu',
      'Bangkalan',
      'Banyuwangi',
      'Bojonegoro',
      'Bondowoso',
      'Gresik',
      'Jember',
      'Jombang',
      'Lamongan',
      'Lumajang',
      'Nganjuk',
      'Sidoarjo',
    ],
    'Banten': [
      'Serang',
      'Tangerang',
      'Cilegon',
      'Tangerang Selatan',
      'Lebak',
      'Pandeglang',
      'Tangerang',
    ],
    'Bali': [
      'Denpasar',
      'Badung',
      'Bangli',
      'Buleleng',
      'Gianyar',
      'Jembrana',
      'Karangasem',
      'Klungkung',
      'Tabanan',
    ],
    'Nusa Tenggara Barat': [
      'Mataram',
      'Bima',
      'Bima',
      'Dompu',
      'Lombok Barat',
      'Lombok Tengah',
      'Lombok Timur',
      'Lombok Utara',
      'Sumbawa',
      'Sumbawa Barat',
    ],
    'Nusa Tenggara Timur': [
      'Kupang',
      'Alor',
      'Belu',
      'Ende',
      'Flores Timur',
      'Kupang',
      'Lembata',
      'Manggarai',
      'Ngada',
      'Sikka',
      'Sumba Barat',
      'Sumba Timur',
      'Timor Tengah Selatan',
      'Timor Tengah Utara',
    ],
    'Kalimantan Barat': [
      'Pontianak',
      'Singkawang',
      'Bengkayang',
      'Kapuas Hulu',
      'Kayong Utara',
      'Ketapang',
      'Kubu Raya',
      'Landak',
      'Melawi',
      'Sambas',
      'Sanggau',
      'Sekadau',
      'Sintang',
    ],
    'Kalimantan Tengah': [
      'Palangka Raya',
      'Barito Selatan',
      'Barito Timur',
      'Barito Utara',
      'Gunung Mas',
      'Kapuas',
      'Katingan',
      'Kotawaringin Barat',
      'Kotawaringin Timur',
      'Lamandau',
      'Murung Raya',
      'Pulang Pisau',
      'Seruyan',
      'Sukamara',
    ],
    'Kalimantan Selatan': [
      'Banjarmasin',
      'Banjarbaru',
      'Balangan',
      'Banjar',
      'Barito Kuala',
      'Hulu Sungai Selatan',
      'Hulu Sungai Tengah',
      'Hulu Sungai Utara',
      'Kotabaru',
      'Tabalong',
      'Tanah Bumbu',
      'Tanah Laut',
      'Tapin',
    ],
    'Kalimantan Timur': [
      'Balikpapan',
      'Samarinda',
      'Bontang',
      'Berau',
      'Kutai Barat',
      'Kutai Kartanegara',
      'Kutai Timur',
      'Mahakam Ulu',
      'Paser',
      'Penajam Paser Utara',
    ],
    'Kalimantan Utara': [
      'Tarakan',
      'Bulungan',
      'Malinau',
      'Nunukan',
      'Tana Tidung',
    ],
    'Sulawesi Utara': [
      'Manado',
      'Bitung',
      'Kotamobagu',
      'Tomohon',
      'Bolaang Mongondow',
      'Kepulauan Sangihe',
      'Kepulauan Talaud',
      'Minahasa',
      'Minahasa Selatan',
      'Minahasa Tenggara',
      'Minahasa Utara',
    ],
    'Sulawesi Tengah': [
      'Palu',
      'Banggai',
      'Banggai Kepulauan',
      'Buol',
      'Donggala',
      'Morowali',
      'Parigi Moutong',
      'Poso',
      'Sigi',
      'Tojo Una-Una',
      'Toli-Toli',
    ],
    'Sulawesi Selatan': [
      'Makassar',
      'Palopo',
      'Parepare',
      'Bantaeng',
      'Barru',
      'Bone',
      'Bulukumba',
      'Enrekang',
      'Gowa',
      'Jeneponto',
      'Luwu',
      'Luwu Timur',
      'Luwu Utara',
      'Maros',
      'Pangkajene dan Kepulauan',
      'Pinrang',
      'Selayar',
      'Sidenreng Rappang',
      'Sinjai',
      'Soppeng',
      'Takalar',
      'Tana Toraja',
      'Wajo',
    ],
    'Sulawesi Tenggara': [
      'Kendari',
      'Bau-Bau',
      'Bombana',
      'Buton',
      'Buton Utara',
      'Kolaka',
      'Kolaka Utara',
      'Konawe',
      'Konawe Selatan',
      'Konawe Utara',
      'Muna',
      'Wakatobi',
    ],
    'Gorontalo': [
      'Gorontalo',
      'Boalemo',
      'Bone Bolango',
      'Gorontalo',
      'Gorontalo Utara',
      'Pohuwato',
    ],
    'Sulawesi Barat': [
      'Majene',
      'Mamasa',
      'Mamuju',
      'Mamuju Utara',
      'Polewali Mandar',
    ],
    'Maluku': [
      'Ambon',
      'Tual',
      'Buru',
      'Kepulauan Aru',
      'Maluku Tengah',
      'Maluku Tenggara',
      'Maluku Tenggara Barat',
      'Seram Bagian Barat',
      'Seram Bagian Timur',
    ],
    'Maluku Utara': [
      'Ternate',
      'Tidore Kepulauan',
      'Halmahera Barat',
      'Halmahera Selatan',
      'Halmahera Tengah',
      'Halmahera Timur',
      'Halmahera Utara',
      'Kepulauan Sula',
      'Pulau Morotai',
    ],
    'Papua Barat': [
      'Sorong',
      'Fakfak',
      'Kaimana',
      'Manokwari',
      'Maybrat',
      'Raja Ampat',
      'Sorong',
      'Sorong Selatan',
      'Tambrauw',
      'Teluk Bintuni',
      'Teluk Wondama',
    ],
    'Papua': [
      'Jayapura',
      'Asmat',
      'Biak Numfor',
      'Boven Digoel',
      'Jayapura',
      'Jayawijaya',
      'Keerom',
      'Kepulauan Yapen',
      'Lanny Jaya',
      'Mamberamo Raya',
      'Merauke',
      'Mimika',
      'Nabire',
      'Nduga',
      'Paniai',
      'Pegunungan Bintang',
      'Puncak',
      'Puncak Jaya',
      'Sarmi',
      'Tolikara',
      'Waropen',
      'Yahukimo',
      'Yalimo',
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  Future<void> _loadExistingData() async {
    // Check if user already has parent profile (edit mode)
    final currentUser = await ref.read(currentUserProvider.future);

    if (currentUser != null && currentUser.fullName.isNotEmpty) {
      // Edit mode - pre-fill form with existing data
      setState(() {
        _isEditMode = true;
        _namaCtrl.text = currentUser.fullName;
        _umurCtrl.text = currentUser.age.toString();
        _sukuCtrl.text = currentUser.ethnicity ?? '';
        _pendidikan = currentUser.education;
        _pekerjaanCtrl.text = currentUser.occupation ?? '';
        _penghasilan = currentUser.incomeRange;
        _alamatCtrl.text = currentUser.address ?? '';
        _provinsi = currentUser.province;
        _kota = currentUser.city;
        _isLoading = false;
      });
    } else {
      // Create mode - empty form
      setState(() {
        _isEditMode = false;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _namaCtrl.dispose();
    _umurCtrl.dispose();
    _sukuCtrl.dispose();
    _pekerjaanCtrl.dispose();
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
    // Validate all fields
    if (_namaCtrl.text.isEmpty ||
        _umurCtrl.text.isEmpty ||
        _sukuCtrl.text.isEmpty ||
        _pendidikan == null ||
        _pekerjaanCtrl.text.isEmpty ||
        _penghasilan == null ||
        _alamatCtrl.text.isEmpty ||
        _kota == null ||
        _provinsi == null) {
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

    // Get UID from provider
    final uid = ref.read(onboardingNotifierProvider.notifier).uid;
    if (uid.isEmpty) {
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

    // Get phone from current user profile
    final currentUser = await ref.read(currentUserProvider.future);
    final phone = currentUser?.phone ?? '';

    // Create parent profile
    final profile = ParentModel(
      uid: uid,
      fullName: _namaCtrl.text.trim(),
      phone: phone,
      age: int.tryParse(_umurCtrl.text) ?? 0,
      ethnicity: _sukuCtrl.text.trim(),
      education: _pendidikan!,
      occupation: _pekerjaanCtrl.text.trim(),
      incomeRange: _penghasilan!,
      address: _alamatCtrl.text.trim(),
      city: _kota!,
      province: _provinsi!,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Save via provider (step 3 = final step)
    final success = await ref
        .read(onboardingNotifierProvider.notifier)
        .saveStep(profile, step: 3);

    if (!mounted) return;

    if (success) {
      // Invalidate currentUserProvider to refresh data
      ref.invalidate(currentUserProvider);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Profil berhasil diperbarui'
                : 'Profil berhasil disimpan',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );

      // Navigate based on mode
      if (_isEditMode) {
        // Edit mode: go back to profile
        context.go(Routes.profile);
      } else {
        // Create mode: continue to child form
        context.go(Routes.childForm);
      }
    } else {
      // Show error from provider
      final error = ref.read(onboardingNotifierProvider);
      final errorMsg =
          error.hasError
              ? error.error.toString().replaceAll('Exception: ', '')
              : 'Gagal menyimpan data. Silakan coba lagi.';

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

  @override
  Widget build(BuildContext context) {
    // Show loading while fetching existing data
    if (_isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF0F4),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F4),
      body: Stack(
        children: [
          // Decorative background
          _BackgroundDecor(),

          SafeArea(
            child: Column(
              children: [
                // ── Header ────────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (_currentStep > 0 || _isEditMode)
                            GestureDetector(
                              onTap:
                                  _currentStep > 0
                                      ? _prevPage
                                      : () => context.go(Routes.profile),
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
                                  Icons.arrow_back_ios_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          else
                            const SizedBox(width: 40),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isEditMode
                                      ? 'Edit Profil Orang Tua'
                                      : 'Profil Orang Tua',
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
                          // Step icon
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.30,
                                  ),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Icon(
                              _currentStep == 0
                                  ? Icons.person_outline_rounded
                                  : _currentStep == 1
                                  ? Icons.school_outlined
                                  : Icons.location_on_outlined,
                              color: Colors.white,
                              size: 22,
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

                // ── Form pages ────────────────────────────────────────────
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
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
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
      padding: const EdgeInsets.only(top: 4, bottom: 30),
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
                  label: 'Umur (tahun)',
                  hint: 'Contoh: 28',
                  controller: _umurCtrl,
                  prefixIcon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Suku/Etnis',
                  hint: 'Contoh: Jawa, Sunda, Batak...',
                  controller: _sukuCtrl,
                  prefixIcon: Icons.people_outline_rounded,
                  textInputAction: TextInputAction.done,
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
      padding: const EdgeInsets.only(top: 4, bottom: 30),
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
                AppTextField(
                  label: 'Pekerjaan',
                  hint: 'Contoh: Guru, Karyawan...',
                  controller: _pekerjaanCtrl,
                  prefixIcon: Icons.work_outline_rounded,
                  textInputAction: TextInputAction.next,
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
    // Get available cities based on selected province
    final availableCities =
        _provinsi != null ? (_kotaByProvinsi[_provinsi!] ?? []) : <String>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 4, bottom: 30),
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
                  items: _provinsiOptions,
                  value: _provinsi,
                  prefixIcon: Icons.map_outlined,
                  onChanged: (v) {
                    setState(() {
                      _provinsi = v;
                      // Reset city when province changes
                      _kota = null;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                // City dropdown - only enabled if province is selected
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
                    onChanged: (v) => setState(() => _kota = v),
                  ),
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
