import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/route_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum BottomNavTab { beranda, grafik, kpsp, profil }

class AppBottomNav extends StatelessWidget {
  final BottomNavTab activeTab;

  const AppBottomNav({super.key, required this.activeTab});

  static const _items = [
    (Icons.home_rounded, Icons.home_outlined, 'Beranda', BottomNavTab.beranda),
    (
      Icons.insights_rounded,
      Icons.insights_outlined,
      'Grafik',
      BottomNavTab.grafik,
    ),
    (
      Icons.assignment_turned_in_rounded,
      Icons.assignment_outlined,
      'KPSP',
      BottomNavTab.kpsp,
    ),
    (
      Icons.person_rounded,
      Icons.person_outline_rounded,
      'Profil',
      BottomNavTab.profil,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFFCE4EC))),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF06292).withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _items.map((item) {
              final active = item.$4 == activeTab;
              return GestureDetector(
                onTap: () => _onTap(context, item.$4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFFFFF0F5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active ? item.$1 : item.$2,
                        size: 24,
                        color: active
                            ? AppColors.primary
                            : const Color(0xFF9E9E9E),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 10,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: active
                              ? AppColors.primary
                              : const Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context, BottomNavTab tab) {
    if (tab == activeTab) return;
    switch (tab) {
      case BottomNavTab.beranda:
        context.go(Routes.dashboard);
      case BottomNavTab.grafik:
        context.go(Routes.growthChart);
      case BottomNavTab.kpsp:
        context.go(Routes.kpsp);
      case BottomNavTab.profil:
        context.go(Routes.profile);
    }
  }
}
