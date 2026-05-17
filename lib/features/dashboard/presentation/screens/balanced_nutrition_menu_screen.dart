import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';

class BalancedNutritionMenuScreen extends StatefulWidget {
  const BalancedNutritionMenuScreen({super.key});

  @override
  State<BalancedNutritionMenuScreen> createState() => _BalancedNutritionMenuScreenState();
}

class _BalancedNutritionMenuScreenState extends State<BalancedNutritionMenuScreen> {
  int _selectedAgeGroup = 0;
  int _activeDay = 0;

  static const _ageGroups = [
    {
      'label': '0–5 Bulan',
      'note': 'ASI eksklusif — tidak diperlukan makanan tambahan.',
      'color': Color(0xFF00897B),
      'bg': Color(0xFFE0F2F1),
      'icon': Icons.water_drop_rounded,
    },
    {
      'label': '6–8 Bulan',
      'note': 'MPASI awal: tekstur halus/puree, 2–3× sehari.',
      'color': Color(0xFFE91E8C),
      'bg': Color(0xFFFCE4EC),
      'icon': Icons.blender_rounded,
    },
    {
      'label': '9–11 Bulan',
      'note': 'Tekstur cincang halus, 3× makan + 1–2× snack.',
      'color': Color(0xFFF57C00),
      'bg': Color(0xFFFFF8E1),
      'icon': Icons.restaurant_rounded,
    },
    {
      'label': '12–23 Bulan',
      'note': 'Makanan keluarga tekstur lunak, 3× makan + 2× snack.',
      'color': Color(0xFF1565C0),
      'bg': Color(0xFFE3F2FD),
      'icon': Icons.child_care_rounded,
    },
    {
      'label': '≥ 24 Bulan',
      'note': 'Makanan keluarga lengkap, 3× makan + 2× snack sehat.',
      'color': Color(0xFF558B2F),
      'bg': Color(0xFFF1F8E9),
      'icon': Icons.dinner_dining_rounded,
    },
  ];

  static const _menus = [
    // 0-5 Bulan - ASI only
    <List<Map<String, dynamic>>>[],
    // 6-8 Bulan
    [
      [
        {'time': 'Pagi', 'name': 'Bubur susu + puree labu kuning', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Siang', 'name': 'Puree ayam + wortel halus', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Sore', 'name': 'Puree pisang + ASI', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Bubur beras + puree brokoli', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Siang', 'name': 'Puree ikan kakap + bayam', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Sore', 'name': 'Puree pepaya + ASI', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Bubur susu + puree ubi ungu', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Siang', 'name': 'Puree hati ayam + wortel', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Sore', 'name': 'Puree alpukat + ASI', 'icon': Icons.nightlight_outlined},
      ],
    ],
    // 9-11 Bulan
    [
      [
        {'time': 'Pagi', 'name': 'Nasi tim ayam + wortel cincang', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Finger food: kukis oat + pisang', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Tim ikan + brokoli + nasi lembek', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Sore', 'name': 'Bubur + telur dadar cincang', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Bubur kuning + tempe halus', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Pisang lumat + ASI', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Nasi lembek + fish cake', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Sore', 'name': 'Sup sayuran + roti tawar', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Nasi tim + telur kocok', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Hati ayam cincang kukus', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Tim tofu + bayam', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Sore', 'name': 'Bubur + puree alpukat', 'icon': Icons.nightlight_outlined},
      ],
    ],
    // 12-23 Bulan
    [
      [
        {'time': 'Pagi', 'name': 'Nasi + telur ceplok + sup sayur', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Buah potong + yogurt', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Nasi + ayam goreng + tumis bayam', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Snack', 'name': 'Roti gandum + selai kacang', 'icon': Icons.fastfood_outlined},
        {'time': 'Malam', 'name': 'Nasi + ikan kukus + buncis', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Bubur ayam + kerupuk + acar', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Pisang + susu UHT', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Nasi + tempe bacem + capcay', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Snack', 'name': 'Ubi rebus + jus jeruk', 'icon': Icons.fastfood_outlined},
        {'time': 'Malam', 'name': 'Nasi + daging sapi + sayur asem', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Roti panggang + telur + susu', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Kacang rebus + air putih', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Nasi + tahu goreng + tumis kangkung', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Snack', 'name': 'Apel potong + keju', 'icon': Icons.fastfood_outlined},
        {'time': 'Malam', 'name': 'Nasi + sop ayam + perkedel', 'icon': Icons.nightlight_outlined},
      ],
    ],
    // ≥ 24 Bulan
    [
      [
        {'time': 'Pagi', 'name': 'Nasi goreng telur + jus jeruk', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Roti gandum + susu', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Nasi + ikan bakar + lalapan', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Snack', 'name': 'Buah campuran', 'icon': Icons.fastfood_outlined},
        {'time': 'Malam', 'name': 'Nasi + soto ayam + perkedel', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Oatmeal susu + buah beri', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Pisang + yogurt', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Nasi + rendang + sayur bayam', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Snack', 'name': 'Ubi kukus + teh tawar', 'icon': Icons.fastfood_outlined},
        {'time': 'Malam', 'name': 'Nasi + pepes tahu + bening bayam', 'icon': Icons.nightlight_outlined},
      ],
      [
        {'time': 'Pagi', 'name': 'Mie rebus telur + sayuran', 'icon': Icons.wb_sunny_outlined},
        {'time': 'Snack', 'name': 'Alpukat + susu UHT', 'icon': Icons.fastfood_outlined},
        {'time': 'Siang', 'name': 'Nasi + ayam kecap + capcay', 'icon': Icons.lunch_dining_outlined},
        {'time': 'Snack', 'name': 'Kacang edamame kukus', 'icon': Icons.fastfood_outlined},
        {'time': 'Malam', 'name': 'Nasi + sup iga + tahu bacem', 'icon': Icons.nightlight_outlined},
      ],
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final group = _ageGroups[_selectedAgeGroup];
    final color = group['color'] as Color;
    final bg = group['bg'] as Color;
    final icon = group['icon'] as IconData;
    final menus = _selectedAgeGroup > 0 ? _menus[_selectedAgeGroup] : <List<Map<String, dynamic>>>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.dashboard);
            }
          },
        ),
        title: Text(
          'Menu Gizi Seimbang',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Age group selector
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _ageGroups.length,
                itemBuilder: (ctx, i) {
                  final isSelected = i == _selectedAgeGroup;
                  final c = _ageGroups[i]['color'] as Color;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedAgeGroup = i;
                        _activeDay = 0;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? c : Colors.white,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: isSelected ? c : const Color(0xFFE0E0E0)),
                      ),
                      child: Center(
                        child: Text(
                          _ageGroups[i]['label'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : const Color(0xFF888888),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Age group info card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Usia ${group['label']}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          group['note'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: color.withOpacity(0.75),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Menu for selected age
            if (_selectedAgeGroup == 0)
              _buildAsiOnlyCard(color, bg, icon)
            else
              _buildDaySelectorAndMenu(menus, color, bg),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.nutrition),
    );
  }

  Widget _buildAsiOnlyCard(Color color, Color bg, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Icon(Icons.water_drop_rounded, size: 56, color: color.withOpacity(0.4)),
          const SizedBox(height: 14),
          Text(
            'ASI Eksklusif',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelectorAndMenu(List<List<Map<String, dynamic>>> menus, Color color, Color bg) {
    return Column(
      children: [
        // Day selector
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: menus.length,
            itemBuilder: (ctx, i) {
              final isSelected = i == _activeDay;
              return GestureDetector(
                onTap: () => setState(() => _activeDay = i),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? color : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: isSelected ? color : const Color(0xFFE0E0E0)),
                  ),
                  child: Center(
                    child: Text(
                      ['Senin', 'Selasa', 'Rabu'][i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : const Color(0xFF888888),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Menu list
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF0E0E8)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: menus[_activeDay].asMap().entries.map((e) {
              final isLast = e.key == menus[_activeDay].length - 1;
              final meal = e.value;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(meal['icon'] as IconData, color: color, size: 18),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal['time'] as String,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                meal['name'] as String,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A0A12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}