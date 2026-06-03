import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/providers/notification_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';
import '../../../../shared/models/kpsp_result_model.dart';


class ChildDashboardScreen extends ConsumerStatefulWidget {
  final String childId;

  const ChildDashboardScreen({super.key, required this.childId});

  @override
  ConsumerState<ChildDashboardScreen> createState() =>
      _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends ConsumerState<ChildDashboardScreen>
    with TickerProviderStateMixin {
  bool _showSuccess = false;
  String _successTitle = '';
  String _successMessage = '';
  IconData _successIcon = Icons.check_circle_rounded;
  bool _popupShown = false;
  Object? _lastProcessedExtra;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(selectedChildProvider.notifier).state = widget.childId;
      }
    });
  }

  @override
  void didUpdateWidget(covariant ChildDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.childId != oldWidget.childId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(selectedChildProvider.notifier).state = widget.childId;
        }
      });
    }
  }

  void _checkForSuccessArgs(Object? extra) {
    if (extra != null && extra is Map<String, dynamic> && !_popupShown) {
      // Hanya tampilkan popup jika ada key yang spesifik (title, message, icon)
      final hasSuccessKeys =
          extra.containsKey('title') ||
          extra.containsKey('message') ||
          extra.containsKey('icon');
      if (hasSuccessKeys) {
        _popupShown = true;
        setState(() {
          _showSuccess = true;
          _successTitle = extra['title'] ?? 'Berhasil!';
          _successMessage = extra['message'] ?? '';
          _successIcon = extra['icon'] ?? Icons.check_circle_rounded;
        });
        _showSuccessPopup();
      }
    }
  }

  void _showSuccessPopup() {
    if (!_showSuccess) return;
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder:
          (ctx) => _ChildSuccessPopup(
            title: _successTitle,
            message: _successMessage,
            icon: _successIcon,
            onDismiss: () {
              Navigator.pop(ctx);
              setState(() {
                _showSuccess = false;
                _popupShown = false;
              });
            },
          ),
    );
  }

  void _setupAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    final childDetailAsync = ref.watch(childDetailProvider(widget.childId));

    final extra = GoRouterState.of(context).extra;
    if (extra != _lastProcessedExtra) {
      _lastProcessedExtra = extra;
      if (extra != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _checkForSuccessArgs(extra);
          }
        });
      }
    }

    return childDetailAsync.when(
      loading: () => _buildLoadingState(),
      error: (_, __) => _buildEmptyState(),
      data: (child) {
        if (child == null) {
          return _buildEmptyState();
        }

        // Jadwalkan ulang notifikasi lokal untuk anak aktif ini
        final immunizations = <Map<String, dynamic>>[];
        for (final immName in child.immunizations) {
          immunizations.add({
            'name': immName,
            'date':
                child.birthDate
                    .add(const Duration(days: 90))
                    .toIso8601String(),
          });
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ref
              .read(notificationSchedulerProvider)
              .rescheduleForChild(
                childId: child.id,
                childName: child.name,
                birthDate: child.birthDate,
                immunizations: immunizations,
              );
        });

        final ageMonths = child.ageMonths;
        final isAboveBetaAge = ageMonths >= 25;

        return Scaffold(
          backgroundColor: AppColors.bgScreen,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildAnimatedAppBar(child),

              if (isAboveBetaAge)
                SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: _buildBetaNoticeSection(child, ageMonths),
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStatusSection(child),
                            const SizedBox(height: 24),

                            _buildQuickActions(child),
                            const SizedBox(height: 24),

                            _buildImmunizationSection(child),
                            const SizedBox(height: 24),

                            _buildKpspSection(child),
                            const SizedBox(height: 24),

                            _buildServicesSection(child, ageMonths),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBetaNoticeSection(ChildModel child, int ageMonths) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
      child: Column(
        children: [
          const SizedBox(height: 8),
          // Main Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.xxl),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.08),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // App icon — berbentuk kotak sesuai icon aplikasi
                Container(
                  width: 120,
                  height: 120,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryLight.withValues(alpha: 0.55),
                        AppColors.amber.withValues(alpha: 0.35),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withValues(alpha: 0.18),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/images/icon.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.amber,
                            border: Border.all(color: AppColors.surface, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.amberDark.withValues(alpha: 0.4),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.rocket_launch_rounded,
                            size: 15,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Beta Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFB74D), Color(0xFFFFA726)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFA726).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'VERSI BETA',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                const Text(
                  'Belum Tersedia untuk Usia Ini',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                    height: 1.3,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),

                // Description
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14,
                      color: AppColors.inkLight,
                      height: 1.5,
                    ),
                    children: [
                      const TextSpan(
                        text:
                            'Aplikasi Growmon saat ini masih dalam tahap beta dan ',
                      ),
                      TextSpan(
                        text:
                            'belum mendukung untuk anak berusia di atas 25 bulan',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark.withValues(alpha: 0.85),
                        ),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Age indicator
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgScreen,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryLight.withValues(alpha: 0.4),
                        ),
                        child: const Icon(
                          Icons.cake_rounded,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Usia anak saat ini',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 11,
                              color: AppColors.inkLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$ageMonths bulan',
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Info items
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.bgScreen,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider, width: 1),
                  ),
                  child: Column(
                    children: [
                      _buildBetaInfoItem(
                        icon: Icons.access_time_rounded,
                        iconColor: AppColors.blueDark,
                        iconBg: AppColors.blue,
                        title: 'Segera Hadir',
                        subtitle:
                            'Fitur untuk usia di atas 25 bulan sedang dalam pengembangan',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: AppColors.divider, height: 1),
                      ),
                      _buildBetaInfoItem(
                        icon: Icons.notifications_active_rounded,
                        iconColor: AppColors.amberDark,
                        iconBg: AppColors.amber,
                        title: 'Dapatkan Notifikasi',
                        subtitle:
                            'Kami akan memberitahu saat fitur ini sudah tersedia',
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: AppColors.divider, height: 1),
                      ),
                      _buildBetaInfoItem(
                        icon: Icons.support_agent_rounded,
                        iconColor: AppColors.sageDark,
                        iconBg: AppColors.sage,
                        title: 'Butuh Bantuan?',
                        subtitle:
                            'Hubungi tim kami untuk informasi lebih lanjut',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Intervensi: Catat Data Pertumbuhan
                _buildGrowthTrackingCard(child),

                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(child: _buildStatistikTerakhirButton(child)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildBetaActionButton(
                        icon: Icons.home_rounded,
                        label: 'Beranda',
                        isPrimary: true,
                        onTap: () => context.go(Routes.dashboard),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Footer note
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.favorite_rounded,
                  size: 14,
                  color: AppColors.primaryDark.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 6),
                Text(
                  'Terima kasih telah menjadi bagian dari perjalanan kami',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    color: AppColors.inkLight.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBetaInfoItem({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBg.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  color: AppColors.inkLight,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBetaActionButton({
    required IconData icon,
    required String label,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          gradient:
              isPrimary
                  ? const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : null,
          color: isPrimary ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: isPrimary ? null : Border.all(color: AppColors.divider, width: 1.5),
          boxShadow:
              isPrimary
                  ? [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                  : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: isPrimary ? Colors.white : AppColors.primaryDark),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isPrimary ? Colors.white : AppColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistikTerakhirButton(ChildModel child) {
    return GestureDetector(
      onTap: () => context.push(Routes.growthChart),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667EEA).withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.insights_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Grafik',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrowthTrackingCard(ChildModel child) {
    // Ambil tanggal lahir anak (tanggal, misal 21)
    final birthDay = child.birthDate.day;
    final today = DateTime.now();

    // Hitung tanggal pencatatan berikutnya di bulan ini (atau bulan depan
    // jika tanggal bulan ini sudah lewat)
    DateTime nextRecordDate = DateTime(today.year, today.month, birthDay);
    if (nextRecordDate.isBefore(DateTime(today.year, today.month, today.day))) {
      nextRecordDate = DateTime(today.year, today.month + 1, birthDay);
    }

    final monthNames = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final isThisMonth =
        nextRecordDate.month == today.month &&
        nextRecordDate.year == today.year;
    final isToday =
        nextRecordDate.year == today.year &&
        nextRecordDate.month == today.month &&
        nextRecordDate.day == today.day;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryLight.withValues(alpha: 0.35),
            AppColors.amber.withValues(alpha: 0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: AppColors.primaryDark.withValues(alpha: 0.12),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF880E4F), Color(0xFFE91E8C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catat Data Pertumbuhan',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pengingat rutin setiap bulan',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11.5,
                        color: AppColors.inkLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Highlight tanggal pencatatan (kotak besar dengan tanggal)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // Kotak tanggal besar
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF880E4F), Color(0xFFE91E8C)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryDark.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$birthDay',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      Text(
                        monthNames[today.month - 1]
                            .substring(0, 3)
                            .toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white.withValues(alpha: 0.9),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catat setiap tanggal $birthDay',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tanggal lahir ${child.name} adalah tanggal $birthDay. Catat pertumbuhan secara rutin setiap bulan.',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11.5,
                          color: AppColors.inkLight,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.event_rounded,
                            size: 12,
                            color: AppColors.primaryDark.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isToday
                                ? 'Jadwal: hari ini'
                                : (isThisMonth
                                    ? 'Berikutnya: ${nextRecordDate.day} ${monthNames[nextRecordDate.month - 1]} ${nextRecordDate.year}'
                                    : 'Berikutnya: ${nextRecordDate.day} ${monthNames[nextRecordDate.month - 1]} ${nextRecordDate.year}'),
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Footer info: mohon orang tua input data saat aplikasi sudah siap
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.campaign_rounded,
                  size: 16,
                  color: AppColors.primaryDark.withValues(alpha: 0.85),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11.5,
                        color: AppColors.inkLight,
                        height: 1.45,
                      ),
                      children: [
                        const TextSpan(text: 'Saat aplikasi sudah siap, '),
                        TextSpan(
                          text:
                              'mohon orang tua untuk menginputkan data pertumbuhan yang sudah dicatat',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark.withValues(alpha: 0.9),
                          ),
                        ),
                        TextSpan(
                          text:
                              ' ke dalam aplikasi agar riwayat tumbuh kembang ${child.name} tersimpan dengan rapi.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            Container(
              height: 300,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Shimmer.fromColors(
                  baseColor: Colors.white.withValues(alpha: 0.15),
                  highlightColor: Colors.white.withValues(alpha: 0.35),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Container(
                        width: 100,
                        height: 100,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 180,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Container(
                          width: 160,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
              child: Shimmer.fromColors(
                baseColor: const Color(0xFFE8D0DC),
                highlightColor: Colors.white,
                child: Column(
                  children: [
                    Container(
                      height: 70,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      height: 130,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      height: 110,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.primaryDark,
          ),
          onPressed:
              () =>
                  context.canPop()
                      ? context.pop()
                      : context.go(Routes.dashboard),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.child_care_rounded,
                size: 50,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Data anak tidak ditemukan',
              style: AppTypography.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedAppBar(ChildModel child) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primaryDark,
      leading: _AnimatedBackButton(
        onPressed:
            () =>
                context.canPop() ? context.pop() : context.go(Routes.dashboard),
      ),
      actions: [
        _AnimatedIconButton(
          icon: Icons.edit_outlined,
          onPressed: () => context.push(Routes.editChildWithId(child.id)),
        ),
        _AnimatedIconButton(
          icon: Icons.delete_outline_rounded,
          onPressed: () => _confirmDeleteChild(child),
        ),
        const SizedBox(width: 8),
      ],
      title: const Text(
        'Dashboard Anak',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          fontFamily: 'PlusJakartaSans',
        ),
      ),
      centerTitle: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryDark, AppColors.primary],
                ),
              ),
            ),
            Positioned(
              top: -20,
              right: -50,
              child: _AnimatedBlob(
                color: Colors.white.withValues(alpha: 0.08),
                size: 200,
              ),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: _AnimatedBlob(
                color: Colors.white.withValues(alpha: 0.05),
                size: 150,
              ),
            ),
            Positioned(
              top: 80,
              right: 80,
              child: _AnimatedBlob(
                color: Colors.white.withValues(alpha: 0.06),
                size: 80,
              ),
            ),
            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  ScaleTransition(
                    scale: _pulseAnim,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child:
                            child.photoUrl != null && child.photoUrl!.isNotEmpty
                                ? Image.network(
                                  child.photoUrl!,
                                  fit: BoxFit.cover,
                                )
                                : AvatarUtils.childAvatar(
                                  ageMonths: child.ageMonths,
                                ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    child.name,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cake_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${child.ageMonths} bulan • ${child.isMale ? 'Laki-laki' : 'Perempuan'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Consumer(
                          builder: (context, ref, _) {
                            final isOnline = ref.watch(
                              connectivityStatusProvider,
                            );
                            return Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    isOnline
                                        ? const Color(0xFF69F0AE)
                                        : const Color(0xFFB0B0B0),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 5),
                        Consumer(
                          builder: (context, ref, _) {
                            final isOnline = ref.watch(
                              connectivityStatusProvider,
                            );
                            return Text(
                              isOnline ? 'AKTIF' : 'OFFLINE',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusSection(ChildModel child) {
    final recordsAsync = ref.watch(growthHistoryProvider(child.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Status Pertumbuhan'),
        const SizedBox(height: 14),
        recordsAsync.when(
          loading:
              () => Column(
                children: [
                  const SkeletonCard(height: 80),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Expanded(child: SkeletonCard(height: 160)),
                      SizedBox(width: 16),
                      Expanded(child: SkeletonCard(height: 160)),
                    ],
                  ),
                ],
              ),
          error: (_, __) => const SizedBox.shrink(),
          data: (records) {
            final sorted = [...records]..sort((a, b) {
              final dateComp = b.measuredAt.compareTo(a.measuredAt);
              if (dateComp != 0) return dateComp;
              return b.id.compareTo(a.id);
            });
            final latest = sorted.isNotEmpty ? sorted.first : null;
            return Column(
              children: [
                _CompactStatusCard(
                  icon: Icons.favorite_rounded,
                  gradient: const [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                  iconColor: AppColors.sageDark,
                  title: 'STATUS GIZI :',
                  status:
                      latest?.zscoreWfl != null
                          ? _getWeightForHeightStatus(latest!.zscoreWfl!)
                          : 'unknown',
                  isLoading: latest == null,
                  onTap: () => context.push(Routes.growthInput),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatusCard(
                        icon: Icons.monitor_weight_rounded,
                        gradient: const [Color(0xFFFFE5DC), Color(0xFFFFD6CC)],
                        iconColor: AppColors.primaryDark,
                        title: 'BERAT BADAN',
                        value:
                            latest != null ? '${latest.weightKg} kg' : '- kg',
                        status:
                            latest?.zscoreWfa != null
                                ? _getWeightForAgeStatus(latest!.zscoreWfa!)
                                : 'unknown',
                        isLoading: latest == null,
                        onTap: () => context.push(Routes.growthInput),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatusCard(
                        icon: Icons.straighten_rounded,
                        gradient: const [Color(0xFFD4E8F0), Color(0xFFB8E0F0)],
                        iconColor: AppColors.blueDark,
                        title:
                            child.ageMonths < 24
                                ? 'PANJANG BADAN'
                                : 'TINGGI BADAN',
                        value:
                            latest != null ? '${latest.heightCm} cm' : '- cm',
                        status:
                            latest?.zscoreLhfa != null
                                ? _getHeightStatus(latest!.zscoreLhfa!)
                                : 'unknown',
                        isLoading: latest == null,
                        onTap: () => context.push(Routes.growthInput),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  String _getHeightStatus(double zscoreLhfa) {
    if (zscoreLhfa < -3) return 'severelyStunted';
    if (zscoreLhfa < -2) return 'stunted';
    if (zscoreLhfa > 3) return 'tall';
    return 'normal';
  }

  String _getWeightForAgeStatus(double zscoreWfa) {
    if (zscoreWfa < -3) return 'severelyUnderweight'; // Gizi Buruk
    if (zscoreWfa < -2) return 'underweight'; // Gizi Kurang
    if (zscoreWfa <= 1) return 'normal';
    return 'overweight';
  }

  String _getWeightForHeightStatus(double zscoreWfl) {
    if (zscoreWfl < -3) return 'severelyWasted'; // Gizi Buruk
    if (zscoreWfl >= -3 && zscoreWfl < -2) return 'wasted'; // Gizi Kurang
    if (zscoreWfl >= -2 && zscoreWfl <= 1) return 'normal'; // Gizi baik
    if (zscoreWfl > 1 && zscoreWfl <= 2)
      return 'possibleOverweight'; // Berisiko
    if (zscoreWfl > 2 && zscoreWfl <= 3) return 'overweight'; // Gizi lebih
    return 'obese'; // Obesitas
  }

  Widget _buildQuickActions(ChildModel child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Aksi Cepat'),
        const SizedBox(height: 12),
        GridView.count(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.85,
          children: [
            _QuickActionTile(
              icon: Icons.add_chart_rounded,
              label: 'Input\nData',
              color: AppColors.primary,
              bgColor: const Color.fromARGB(
                255,
                234,
                167,
                186,
              ).withValues(alpha: 0.3),
              onTap: () => context.push(Routes.growthInput),
              delay: 0,
            ),
            _QuickActionTile(
              icon: Icons.psychology_rounded,
              label: 'KPSP',
              color: AppColors.sageDark,
              bgColor: AppColors.sage.withValues(alpha: 0.4),
              onTap: () => context.push(Routes.kpsp),
              delay: 100,
            ),
            _QuickActionTile(
              icon: Icons.show_chart_rounded,
              label: 'Grafik',
              color: AppColors.blueDark,
              bgColor: AppColors.blue.withValues(alpha: 0.4),
              onTap: () => context.push(Routes.growthChart),
              delay: 200,
            ),
            _QuickActionTile(
              icon: Icons.history_rounded,
              label: 'Riwayat',
              color: AppColors.purpleDark,
              bgColor: AppColors.purple.withValues(alpha: 0.4),
              onTap: () => context.push(Routes.growthHistoryWithId(child.id)),
              delay: 300,
            ),
          ],
        ),
        const SizedBox(height: 20),
        _AnimatedButton(
          icon: Icons.analytics_rounded,
          label: 'Lihat Hasil & Rekomendasi',
          gradient: const [AppColors.primary, AppColors.primaryDark],
          onTap: () => context.push(Routes.result),
        ),
      ],
    );
  }

  Widget _buildImmunizationSection(ChildModel child) {
    final imunisasiItems = [
      {'name': 'BCG', 'icon': Icons.healing_rounded},
      {'name': 'DPT 1', 'icon': Icons.vaccines_rounded},
      {'name': 'DPT 2', 'icon': Icons.vaccines_rounded},
      {'name': 'DPT 3', 'icon': Icons.vaccines_rounded},
      {'name': 'Polio 1', 'icon': Icons.science_rounded},
      {'name': 'Polio 2', 'icon': Icons.science_rounded},
      {'name': 'Polio 3', 'icon': Icons.science_rounded},
      {'name': 'Polio 4', 'icon': Icons.science_rounded},
      {'name': 'Campak', 'icon': Icons.medical_services_rounded},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: _SectionTitle(title: 'Status Imunisasi')),
            GestureDetector(
              onTap: () => _showImmunizationDialog(child),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.edit_rounded, size: 14, color: AppColors.primaryDark),
                    SizedBox(width: 4),
                    Text(
                      'Update',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${child.immunizations.length}/${imunisasiItems.length}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const Text(
                          'Imunisasi selesai',
                          style: TextStyle(fontSize: 13, color: AppColors.inkLight),
                        ),
                      ],
                    ),
                  ),
                  _CircularProgress(
                    progress:
                        child.immunizations.length / imunisasiItems.length,
                    size: 70,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.divider, height: 1),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.3,
                ),
                itemCount: imunisasiItems.length,
                itemBuilder: (_, i) {
                  final item = imunisasiItems[i];
                  final isDone = child.immunizations.contains(item['name']);
                  return _ImmunizationBadge(
                    icon: item['icon'] as IconData,
                    label: item['name'] as String,
                    isDone: isDone,
                    delay: i * 50,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpspSection(ChildModel child) {
    final kpspAsync = ref.watch(kpspResultProvider(child.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Perkembangan Kognitif'),
        const SizedBox(height: 14),
        kpspAsync.when(
          loading: () => const SkeletonCard(height: 140),
          error: (_, __) => const SizedBox.shrink(),
          data: (kpsp) {
            final hasData = kpsp != null;
            final score = hasData ? kpsp.score : 0;
            final total = hasData ? kpsp.answers.length : 10;

            final Color primaryColor;
            final Color secondaryColor;
            final String description;
            final List<Color> circleGradient;

            if (!hasData) {
              primaryColor = AppColors.sageDark;
              secondaryColor = AppColors.sage;
              description = 'Lakukan evaluasi KPSP untuk melihat perkembangan anak';
              circleGradient = [
                AppColors.sageDark,
                AppColors.sageDark.withValues(alpha: 0.7),
              ];
            } else {
              switch (kpsp.interpretation) {
                case KpspInterpretation.appropriate:
                  primaryColor = AppColors.sageDark;
                  secondaryColor = AppColors.sage;
                  description = 'Anak berkembang sesuai usia';
                  circleGradient = [
                    AppColors.sageDark,
                    AppColors.sageDark.withValues(alpha: 0.7),
                  ];
                  break;
                case KpspInterpretation.doubtful:
                  primaryColor = AppColors.amberDark;
                  secondaryColor = AppColors.amber;
                  description = 'Perlu stimulasi lebih intensif';
                  circleGradient = [
                    AppColors.amberDark,
                    AppColors.amber.withValues(alpha: 0.8),
                  ];
                  break;
                case KpspInterpretation.deviation:
                  primaryColor = AppColors.primary;
                  secondaryColor = AppColors.primaryContainer;
                  description = 'Segera konsultasi ke dokter';
                  circleGradient = [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.7),
                  ];
                  break;
              }
            }

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    secondaryColor.withValues(alpha: 0.3),
                    AppColors.surface,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: circleGradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          hasData ? '$score' : '-',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '/$total',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: secondaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            hasData
                                ? kpsp.interpretation.label.toUpperCase()
                                : 'BELUM DIEVALUASI',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: primaryColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.inkLight,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => context.push(Routes.kpsp),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryDark,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              hasData ? ' Evaluasi Ulang' : ' Mulai Evaluasi',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildServicesSection(ChildModel child, int ageMonths) {
    final services = [
      {
        'icon': Icons.restaurant_menu_rounded,
        'title': 'Menu Gizi Seimbang',
        'subtitle': 'Rekomendasi menu harian',
        'color': AppColors.primary,
        'route': Routes.ageSpecificNutrition,
        'extra': ageMonths,
      },
      {
        'icon': Icons.soup_kitchen_rounded,
        'title': 'Panduan MPASI',
        'subtitle': 'Resep makanan tambahan',
        'color': AppColors.amberDark,
        'route': Routes.ageSpecificMpasi,
        'extra': ageMonths,
      },
      {
        'icon': Icons.local_hospital_rounded,
        'title': 'Faskes Terdekat',
        'subtitle': 'Temukan klinik & puskesmas',
        'color': AppColors.blueDark,
        'route': Routes.nearbyFaskes,
        'extra': child,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(title: 'Layanan'),
        const SizedBox(height: 14),
        ...services.asMap().entries.map((entry) {
          final i = entry.key;
          final service = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ServiceCard(
              icon: service['icon'] as IconData,
              title: service['title'] as String,
              subtitle: service['subtitle'] as String,
              color: service['color'] as Color,
              onTap:
                  () => context.push(
                    service['route'] as String,
                    extra: service['extra'],
                  ),
              delay: i * 100,
            ),
          );
        }),
      ],
    );
  }

  void _showImmunizationDialog(ChildModel child) {
    final Set<String> selectedImmunizations = Set.from(child.immunizations);
    final imunisasiItems = [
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setDialogState) {
              return Container(
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xxl),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.vaccines_rounded,
                              color: AppColors.primaryDark,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Text(
                              'Edit Status Imunisasi',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          Text(
                            '${selectedImmunizations.length}/${imunisasiItems.length}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: AppColors.divider, height: 1),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.0,
                            ),
                        itemCount: imunisasiItems.length,
                        itemBuilder: (_, i) {
                          final item = imunisasiItems[i];
                          final isSelected = selectedImmunizations.contains(
                            item,
                          );
                          return GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                if (isSelected) {
                                  selectedImmunizations.remove(item);
                                } else {
                                  selectedImmunizations.add(item);
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.sage : AppColors.bgScreen,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                border: Border.all(
                                  color: isSelected ? AppColors.sageDark : AppColors.divider,
                                  width: isSelected ? 2 : 1,
                                ),
                                boxShadow:
                                    isSelected
                                        ? [
                                          BoxShadow(
                                            color: AppColors.sageDark.withValues(
                                              alpha: 0.2,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                        : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color:
                                          isSelected
                                              ? AppColors.sageDark
                                              : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? AppColors.sageDark
                                                : AppColors.inkLight,
                                        width: 2,
                                      ),
                                    ),
                                    child:
                                        isSelected
                                            ? const Icon(
                                              Icons.check_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            )
                                            : null,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color:
                                          isSelected
                                              ? AppColors.sageDark
                                              : AppColors.inkLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: () async {
                            final uid = ref.read(authStateProvider).value?.uid;
                            if (uid == null) return;

                            final updatedChild = child.copyWith(
                              immunizations: selectedImmunizations.toList(),
                            );
                            await ref
                                .read(childNotifierProvider.notifier)
                                .updateChild(updatedChild);

                            if (!context.mounted) return;
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Status imunisasi berhasil diperbarui',
                                ),
                                backgroundColor: AppColors.sageDark,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Simpan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  Future<void> _confirmDeleteChild(ChildModel child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFF880E4F),
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'Hapus Data Anak?',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ],
            ),
            content: Text(
              'Data "${child.name}" akan dihapus permanen.',
              style: const TextStyle(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF880E4F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirmed != true || !mounted) return;

    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;

    await ref.read(childNotifierProvider.notifier).deleteChild(uid, child.id);

    if (!mounted) return;

    ref.read(selectedChildProvider.notifier).state = null;
    context.canPop() ? context.pop() : context.go(Routes.dashboard);
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.primaryDark,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final Color iconColor;
  final String title;
  final String value;
  final String status;
  final bool isLoading;
  final VoidCallback onTap;

  const _StatusCard({
    required this.icon,
    required this.gradient,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.status,
    required this.isLoading,
    required this.onTap,
  });

  static const _goodStatuses = ['normal', 'good', 'tall'];
  static const _warningStatuses = [
    'underweight',
    'stunted',
    'wasted',
    'possibleOverweight',
    'overweight',
  ];
  static const _severeStatuses = [
    'severe',
    'severelyUnderweight',
    'obese',
    'over',
    'severelyWasted',
    'severelyStunted',
  ];

  List<Color> get statusGradient {
    if (_goodStatuses.contains(status)) {
      return [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)];
    } else if (_warningStatuses.contains(status)) {
      return [const Color(0xFFFFF3E0), const Color(0xFFFFE0B2)];
    } else if (_severeStatuses.contains(status)) {
      return [const Color(0xFFFFEBEE), const Color(0xFFFFCDD2)];
    }
    return [const Color(0xFFF5F5F5), const Color(0xFFE0E0E0)];
  }

  Color get statusIconColor {
    if (_goodStatuses.contains(status)) {
      return const Color(0xFF4CAF50);
    } else if (_warningStatuses.contains(status)) {
      return const Color(0xFFF57C00);
    } else if (_severeStatuses.contains(status)) {
      return const Color(0xFFE11D48);
    }
    return AppColors.textHint;
  }

  IconData? get statusIndicatorIcon {
    if (_goodStatuses.contains(status)) {
      return Icons.check_circle_rounded;
    } else if (_warningStatuses.contains(status)) {
      return Icons.warning_rounded;
    } else if (_severeStatuses.contains(status)) {
      return Icons.error_rounded;
    }
    return null;
  }

  String get statusLabel {
    if (title == 'BERAT BADAN') {
      return switch (status) {
        'severelyUnderweight' => 'Berat Badan Sangat Kurang',
        'underweight' => 'Berat Badan Kurang',
        'normal' => 'Berat Badan Normal',
        'overweight' => 'Risiko Berat Badan Lebih',
        _ => '-',
      };
    }
    return switch (status) {
      'good' => 'Gizi Baik',
      'under' => 'Gizi Kurang',
      'severe' => 'Gizi Buruk',
      'over' => 'Gizi Lebih',
      'obese' => 'Obesitas',
      'normal' => 'Normal',
      'stunted' => 'Pendek (stunted)',
      'severelyStunted' => 'Sangat Pendek',
      'tall' => 'Tinggi',
      'wasted' => 'Gizi Kurang',
      'severelyWasted' => 'Gizi Buruk',
      'severelyUnderweight' => 'Berat Badan Sangat Kurang',
      'underweight' => 'Berat Badan Kurang',
      'overweight' => 'Gizi Lebih',
      'possibleOverweight' => 'Berisiko Gizi Lebih',
      _ => '-',
    };
  }

  Color get statusColor => switch (status) {
    'good' ||
    'normal' ||
    'tall' => const Color(0xFF4CAF50), // Hijau - Gizi baik
    'underweight' ||
    'stunted' ||
    'wasted' ||
    'possibleOverweight' ||
    'overweight' =>
      const Color(0xFFF57C00), // Orange - Gizi kurang / berisiko
    'over' ||
    'obese' ||
    'severe' ||
    'severelyWasted' ||
    'severelyStunted' ||
    'severelyUnderweight' =>
      const Color(0xFFE11D48), // Merah - Gizi lebih / buruk
    _ => AppColors.textHint,
  };

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 350;
    final currentGradient = statusGradient;
    final currentIconColor = statusIconColor;
    final statusIndicator = statusIndicatorIcon;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isNarrow ? 12 : 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: currentGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: currentIconColor.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isNarrow ? 8 : 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: currentIconColor,
                        size: isNarrow ? 18 : 22,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isNarrow ? 12 : 16),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isNarrow ? 10 : 11,
                    fontWeight: FontWeight.w700,
                    color: currentIconColor.withValues(alpha: 0.7),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isNarrow ? 22 : 26,
                    fontWeight: FontWeight.w900,
                    color: currentIconColor,
                    letterSpacing: -0.5,
                  ),
                ),
                if (status != 'unknown' && statusLabel != '-') ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: isNarrow ? 9 : 10,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (statusIndicator != null)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: currentIconColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    statusIndicator,
                    color: Colors.white,
                    size: isNarrow ? 12 : 14,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CompactStatusCard extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final Color iconColor;
  final String title;
  final String status;
  final bool isLoading;
  final VoidCallback onTap;

  const _CompactStatusCard({
    required this.icon,
    required this.gradient,
    required this.iconColor,
    required this.title,
    required this.status,
    required this.isLoading,
    required this.onTap,
  });

  static const _goodStatuses = ['normal', 'good', 'tall'];
  static const _warningStatuses = [
    'underweight',
    'stunted',
    'wasted',
    'possibleOverweight',
  ];
  static const _severeStatuses = [
    'severe',
    'severelyUnderweight',
    'obese',
    'over',
    'severelyWasted',
    'overweight',
    'severelyStunted',
  ];

  List<Color> get statusGradient {
    if (_goodStatuses.contains(status)) {
      return [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)];
    } else if (_warningStatuses.contains(status)) {
      return [const Color(0xFFFFF3E0), const Color(0xFFFFE0B2)];
    } else if (_severeStatuses.contains(status)) {
      return [const Color(0xFFFFEBEE), const Color(0xFFFFCDD2)];
    }
    return [const Color(0xFFF5F5F5), const Color(0xFFE0E0E0)];
  }

  Color get statusIconColor {
    if (_goodStatuses.contains(status)) {
      return const Color(0xFF4CAF50);
    } else if (_warningStatuses.contains(status)) {
      return const Color(0xFFF57C00);
    } else if (_severeStatuses.contains(status)) {
      return const Color(0xFFE11D48);
    }
    return AppColors.textHint;
  }

  IconData? get statusIndicatorIcon {
    if (_goodStatuses.contains(status)) {
      return Icons.check_circle_rounded;
    } else if (_warningStatuses.contains(status)) {
      return Icons.warning_rounded;
    } else if (_severeStatuses.contains(status)) {
      return Icons.error_rounded;
    }
    return null;
  }

  String get statusLabel => switch (status) {
    'good' => 'Gizi Baik',
    'under' => 'Gizi Kurang',
    'severe' => 'Gizi Buruk',
    'over' => 'Gizi Lebih',
    'obese' => 'Obesitas',
    'normal' => 'Normal',
    'stunted' => 'Pendek (stunted)',
    'severelyStunted' => 'Sangat Pendek',
    'tall' => 'Tinggi',
    'wasted' => 'Gizi Kurang',
    'severelyWasted' => 'Gizi Buruk',
    'severelyUnderweight' => 'Berat Badan Sangat Kurang',
    'underweight' => 'Berat Badan Kurang',
    'overweight' => 'Gizi Lebih',
    'possibleOverweight' => 'Berisiko Gizi Lebih',
    _ => '-',
  };

  Color get statusColor => switch (status) {
    'good' ||
    'normal' ||
    'tall' => const Color(0xFF4CAF50), // Hijau - Gizi baik
    'underweight' || 'stunted' || 'wasted' || 'possibleOverweight' =>
      const Color(0xFFF57C00), // Orange - Gizi kurang / berisiko
    'over' ||
    'obese' ||
    'severe' ||
    'severelyWasted' ||
    'severelyStunted' ||
    'severelyUnderweight' ||
    'overweight' => const Color(0xFFE11D48), // Merah - Gizi lebih / buruk
    _ => AppColors.textHint,
  };

  @override
  Widget build(BuildContext context) {
    final currentGradient = statusGradient;
    final currentIconColor = statusIconColor;
    final statusIndicator = statusIndicatorIcon;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: currentGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: currentIconColor.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: statusIconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: currentIconColor.withValues(alpha: 0.7),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      if (status != 'unknown' && statusLabel != '-') ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(width: 8),
                        Text(
                          isLoading ? 'Memuat...' : '-',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: currentIconColor.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (statusIndicator != null)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: currentIconColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(statusIndicator, color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;
  final int delay;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
    required this.delay,
  });

  @override
  State<_QuickActionTile> createState() => _QuickActionTileState();
}

class _QuickActionTileState extends State<_QuickActionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnim = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    _fadeAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.bgColor,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, color: widget.color, size: 28),
                const SizedBox(height: 6),
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: widget.color,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _AnimatedButton({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: [
              BoxShadow(
                color: widget.gradient.first.withValues(alpha: 0.4),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImmunizationBadge extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isDone;
  final int delay;

  const _ImmunizationBadge({
    required this.icon,
    required this.label,
    required this.isDone,
    required this.delay,
  });

  @override
  State<_ImmunizationBadge> createState() => _ImmunizationBadgeState();
}

class _ImmunizationBadgeState extends State<_ImmunizationBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: widget.isDone ? AppColors.sage.withValues(alpha: 0.3) : AppColors.bgScreen,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isDone ? AppColors.sageDark : AppColors.divider,
            width: widget.isDone ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.icon,
              color: widget.isDone ? AppColors.sageDark : AppColors.inkLight,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: widget.isDone ? AppColors.sageDark : AppColors.inkLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularProgress extends StatelessWidget {
  final double progress;
  final double size;

  const _CircularProgress({required this.progress, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 8,
              backgroundColor: AppColors.divider,
              valueColor: const AlwaysStoppedAnimation(AppColors.divider),
            ),
          ),
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 8,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation(
                progress >= 1.0 ? AppColors.sageDark : AppColors.primaryDark,
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Center(
            child: Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final int delay;

  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    required this.delay,
  });

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnim,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(widget.icon, color: widget.color, size: 26),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.inkLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: widget.color.withValues(alpha: 0.7),
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedBackButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _AnimatedBackButton({required this.onPressed});

  @override
  State<_AnimatedBackButton> createState() => _AnimatedBackButtonState();
}

class _AnimatedBackButtonState extends State<_AnimatedBackButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..forward();
    _scaleAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _AnimatedIconButton({required this.icon, required this.onPressed});

  @override
  State<_AnimatedIconButton> createState() => _AnimatedIconButtonState();
}

class _AnimatedIconButtonState extends State<_AnimatedIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..forward();
    _scaleAnim = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: IconButton(
        icon: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(widget.icon, color: Colors.white, size: 18),
        ),
        onPressed: widget.onPressed,
      ),
    );
  }
}

class _AnimatedBlob extends StatefulWidget {
  final Color color;
  final double size;

  const _AnimatedBlob({required this.color, required this.size});

  @override
  State<_AnimatedBlob> createState() => _AnimatedBlobState();
}

class _AnimatedBlobState extends State<_AnimatedBlob>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _scaleAnim = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color),
      ),
    );
  }
}

class _ChildSuccessPopup extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final VoidCallback onDismiss;

  const _ChildSuccessPopup({
    required this.title,
    required this.message,
    required this.icon,
    required this.onDismiss,
  });

  @override
  State<_ChildSuccessPopup> createState() => _ChildSuccessPopupState();
}

class _ChildSuccessPopupState extends State<_ChildSuccessPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _checkAnim;
  late Animation<double> _rotateAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    _checkAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.9, curve: Curves.fastOutSlowIn),
      ),
    );

    _rotateAnim = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.rotate(
            angle: _rotateAnim.value,
            child: ScaleTransition(scale: _scaleAnim, child: child),
          );
        },
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.primaryLight, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.18),
                  blurRadius: 36,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.9),
                  blurRadius: 0,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -8,
                  left: 40,
                  child: AnimatedBuilder(
                    animation: _checkAnim,
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _checkAnim.value,
                        child: const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFFFB1C2),
                          size: 16,
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 24,
                  right: 36,
                  child: AnimatedBuilder(
                    animation: _checkAnim,
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _checkAnim.value,
                        child: const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFD54F),
                          size: 14,
                        ),
                      );
                    },
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _checkAnim,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [const Color(0xFFFF8DA1), AppColors.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.35),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              widget.icon,
                              size: 46,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                        letterSpacing: -0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.message,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        color: AppColors.inkLight,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _checkAnim,
                      builder: (context, child) {
                        return Container(
                          height: 5,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _checkAnim.value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [const Color(0xFFFF8DA1), AppColors.primary],
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: widget.onDismiss,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
