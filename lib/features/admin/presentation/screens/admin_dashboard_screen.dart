import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/admin_provider.dart';
import 'admin_dashboard_tab.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('🔵 [AdminDashboard] Initializing provider...');
      ref.read(adminChildrenProvider);
      _checkUserData();
    });
  }

  void _checkUserData() {
    Future.microtask(() async {
      try {
        final repo = ref.read(authRepositoryProvider);
        final role = await repo.getCurrentUserRole();

        if (!mounted) return;

        if (role == null) {
          debugPrint('🔴 [AdminDashboard] User not found');
          await repo.logout();
          if (mounted) context.go(Routes.welcome);
          return;
        }

        if (role != 'admin') {
          if (mounted) context.go(Routes.dashboard);
        }
      } catch (e) {
        debugPrint('🔴 [AdminDashboard] Error checking user data: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const AdminDashboardTab();
  }
}
