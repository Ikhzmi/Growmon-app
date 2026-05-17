import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class AgeSpecificNutritionScreen extends StatefulWidget {
  final int ageMonths;
  const AgeSpecificNutritionScreen({super.key, required this.ageMonths});

  @override
  State<AgeSpecificNutritionScreen> createState() => _AgeSpecificNutritionScreenState();
}

class _AgeSpecificNutritionScreenState extends State<AgeSpecificNutritionScreen> {
  int _activeDay = 0;

  static _AgeGroup _getGroup(int months) {
    if (months < 6) {
      return _AgeGroup(
        label: '0–5 Bulan',
        note: 'ASI eksklusif — tidak diperlukan makanan tambahan.',
        menus: [],
        color: const Color(0xFF00897B),
        bg: const Color(0xFFE0F2F1),
        icon: Icons.water_drop_rounded,
      );
    } else if (months < 9) {
      return _AgeGroup(
        label: '6–8 Bulan',
        note: 'MPASI awal: tekstur halus/puree, 2–3× sehari.',
        color: const Color(0xFFE91E8C),
        bg: const Color(0xFFFCE4EC),
        icon: Icons.blender_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal('Pagi', 'Bubur susu + puree labu kuning', Icons.wb_sunny_outlined),
            _Meal('Siang', 'Puree ayam + wortel halus', Icons.lunch_dining_outlined),
            _Meal('Sore', 'Puree pisang + ASI', Icons.nightlight_outlined),
          ]),
          _DayMenu('Selasa', [
            _Meal('Pagi', 'Bubur beras + puree brokoli', Icons.wb_sunny_outlined),
            _Meal('Siang', 'Puree ikan kakap + bayam', Icons.lunch_dining_outlined),
            _Meal('Sore', 'Puree pepaya + ASI', Icons.nightlight_outlined),
          ]),
          _DayMenu('Rabu', [
            _Meal('Pagi', 'Bubur susu + puree ubi ungu', Icons.wb_sunny_outlined),
            _Meal('Siang', 'Puree hati ayam + wortel', Icons.lunch_dining_outlined),
            _Meal('Sore', 'Puree alpukat + ASI', Icons.nightlight_outlined),
          ]),
        ],
      );
    } else if (months < 12) {
      return _AgeGroup(
        label: '9–11 Bulan',
        note: 'Tekstur cincang halus, 3× makan + 1–2× snack.',
        color: const Color(0xFFF57C00),
        bg: const Color(0xFFFFF8E1),
        icon: Icons.restaurant_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal('Pagi', 'Nasi tim ayam + wortel cincang', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Finger food: kukis oat + pisang', Icons.fastfood_outlined),
            _Meal('Siang', 'Tim ikan + brokoli + nasi lembek', Icons.lunch_dining_outlined),
            _Meal('Sore', 'Bubur + telur dadar cincang', Icons.nightlight_outlined),
          ]),
          _DayMenu('Selasa', [
            _Meal('Pagi', 'Bubur kuning + tempe halus', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Pisang lumat + ASI', Icons.fastfood_outlined),
            _Meal('Siang', 'Nasi lembek + fish cake', Icons.lunch_dining_outlined),
            _Meal('Sore', 'Sup sayuran + roti tawar', Icons.nightlight_outlined),
          ]),
          _DayMenu('Rabu', [
            _Meal('Pagi', 'Nasi tim + telur kocok', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Hati ayam cincang kukus', Icons.fastfood_outlined),
            _Meal('Siang', 'Tim tofu + bayam', Icons.lunch_dining_outlined),
            _Meal('Sore', 'Bubur + puree alpukat', Icons.nightlight_outlined),
          ]),
        ],
      );
    } else if (months < 24) {
      return _AgeGroup(
        label: '12–23 Bulan',
        note: 'Makanan keluarga tekstur lunak, 3× makan + 2× snack.',
        color: const Color(0xFF1565C0),
        bg: const Color(0xFFE3F2FD),
        icon: Icons.child_care_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal('Pagi', 'Nasi + telur ceplok + sup sayur', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Buah potong + yogurt', Icons.fastfood_outlined),
            _Meal('Siang', 'Nasi + ayam goreng + tumis bayam', Icons.lunch_dining_outlined),
            _Meal('Snack', 'Roti gandum + selai kacang', Icons.fastfood_outlined),
            _Meal('Malam', 'Nasi + ikan kukus + buncis', Icons.nightlight_outlined),
          ]),
          _DayMenu('Selasa', [
            _Meal('Pagi', 'Bubur ayam + kerupuk + acar', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Pisang + susu UHT', Icons.fastfood_outlined),
            _Meal('Siang', 'Nasi + tempe bacem + capcay', Icons.lunch_dining_outlined),
            _Meal('Snack', 'Ubi rebus + jus jeruk', Icons.fastfood_outlined),
            _Meal('Malam', 'Nasi + daging sapi + sayur asem', Icons.nightlight_outlined),
          ]),
          _DayMenu('Rabu', [
            _Meal('Pagi', 'Roti panggang + telur + susu', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Kacang rebus + air putih', Icons.fastfood_outlined),
            _Meal('Siang', 'Nasi + tahu goreng + tumis kangkung', Icons.lunch_dining_outlined),
            _Meal('Snack', 'Apel potong + keju', Icons.fastfood_outlined),
            _Meal('Malam', 'Nasi + sop ayam + perkedel', Icons.nightlight_outlined),
          ]),
        ],
      );
    } else {
      return _AgeGroup(
        label: '≥ 24 Bulan',
        note: 'Makanan keluarga lengkap, 3× makan + 2× snack sehat.',
        color: const Color(0xFF558B2F),
        bg: const Color(0xFFF1F8E9),
        icon: Icons.dinner_dining_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal('Pagi', 'Nasi goreng telur + jus jeruk', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Roti gandum + susu', Icons.fastfood_outlined),
            _Meal('Siang', 'Nasi + ikan bakar + lalapan', Icons.lunch_dining_outlined),
            _Meal('Snack', 'Buah campuran', Icons.fastfood_outlined),
            _Meal('Malam', 'Nasi + soto ayam + perkedel', Icons.nightlight_outlined),
          ]),
          _DayMenu('Selasa', [
            _Meal('Pagi', 'Oatmeal susu + buah beri', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Pisang + yogurt', Icons.fastfood_outlined),
            _Meal('Siang', 'Nasi + rendang + sayur bayam', Icons.lunch_dining_outlined),
            _Meal('Snack', 'Ubi kukus + teh tawar', Icons.fastfood_outlined),
            _Meal('Malam', 'Nasi + pepes tahu + bening bayam', Icons.nightlight_outlined),
          ]),
          _DayMenu('Rabu', [
            _Meal('Pagi', 'Mie rebus telur + sayuran', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Alpukat + susu UHT', Icons.fastfood_outlined),
            _Meal('Siang', 'Nasi + ayam kecap + capcay', Icons.lunch_dining_outlined),
            _Meal('Snack', 'Kacang edamame kukus', Icons.fastfood_outlined),
            _Meal('Malam', 'Nasi + sup iga + tahu bacem', Icons.nightlight_outlined),
          ]),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = _getGroup(widget.ageMonths);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
          onPressed: () => context.pop(),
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
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: group.bg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: group.color.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: group.color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(group.icon, color: group.color, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Usia ${group.label}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: group.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          group.note,
                          style: TextStyle(
                            fontSize: 12,
                            color: group.color.withValues(alpha: 0.75),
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
            if (group.menus.isEmpty)
              _buildAsiCard(group)
            else
              _buildMenu(group),
          ],
        ),
      ),
    );
  }

  Widget _buildAsiCard(_AgeGroup group) {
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
          Icon(Icons.water_drop_rounded, size: 56, color: group.color.withValues(alpha: 0.4)),
          const SizedBox(height: 14),
          Text(
            'ASI Eksklusif',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: group.color),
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

  Widget _buildMenu(_AgeGroup group) {
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: group.menus.length,
            itemBuilder: (ctx, i) {
              final isSelected = i == _activeDay;
              return GestureDetector(
                onTap: () => setState(() => _activeDay = i),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? group.color : Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: isSelected ? group.color : const Color(0xFFE0E0E0),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      group.menus[i].day,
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
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFF0E0E8)),
            boxShadow: [
              BoxShadow(
                color: group.color.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: group.menus[_activeDay].meals.asMap().entries.map((e) {
              final isLast = e.key == group.menus[_activeDay].meals.length - 1;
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
                            color: group.bg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(meal.icon, color: group.color, size: 18),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal.time,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: group.color,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                meal.name,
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

class _AgeGroup {
  final String label, note;
  final List<_DayMenu> menus;
  final Color color, bg;
  final IconData icon;
  _AgeGroup({
    required this.label,
    required this.note,
    required this.menus,
    required this.color,
    required this.bg,
    required this.icon,
  });
}

class _DayMenu {
  final String day;
  final List<_Meal> meals;
  _DayMenu(this.day, this.meals);
}

class _Meal {
  final String time, name;
  final IconData icon;
  _Meal(this.time, this.name, this.icon);
}
