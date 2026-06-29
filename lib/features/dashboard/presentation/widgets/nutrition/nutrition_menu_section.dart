import 'package:flutter/material.dart';
import '../common/section_header.dart';

/// Section menu gizi harian berdasarkan usia anak.
class NutritionMenuSection extends StatefulWidget {
  final int ageMonths;
  const NutritionMenuSection({super.key, required this.ageMonths});
  @override
  State<NutritionMenuSection> createState() => _NutritionMenuSectionState();
}

class _NutritionMenuSectionState extends State<NutritionMenuSection> {
  int _activeDay = 0;

  _NutritionGroup get _group {
    final m = widget.ageMonths;
    if (m < 6) {
      return _NutritionGroup(label: '0–5 Bulan', note: 'ASI eksklusif — tidak diperlukan makanan tambahan.', menus: [], color: const Color(0xFF00897B), bg: const Color(0xFFE0F2F1), icon: Icons.water_drop_rounded);
    } else if (m < 9) {
      const c = Color(0xFFE91E8C); const bg = Color(0xFFFCE4EC);
      return _NutritionGroup(label: '6–8 Bulan', note: 'MPASI awal: tekstur halus/puree, 2–3× sehari.', color: c, bg: bg, icon: Icons.blender_rounded, menus: [
        _DayMenu(day: 'Senin', meals: [_Meal('Pagi', 'Bubur susu + puree labu kuning', Icons.wb_sunny_outlined), _Meal('Siang', 'Puree ayam + wortel halus', Icons.lunch_dining_outlined), _Meal('Sore', 'Puree pisang + ASI', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Selasa', meals: [_Meal('Pagi', 'Bubur beras + puree brokoli', Icons.wb_sunny_outlined), _Meal('Siang', 'Puree ikan kakap + bayam', Icons.lunch_dining_outlined), _Meal('Sore', 'Puree pepaya + ASI', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Rabu', meals: [_Meal('Pagi', 'Bubur susu + puree ubi ungu', Icons.wb_sunny_outlined), _Meal('Siang', 'Puree hati ayam + wortel', Icons.lunch_dining_outlined), _Meal('Sore', 'Puree alpukat + ASI', Icons.nightlight_outlined)]),
      ]);
    } else if (m < 12) {
      const c = Color(0xFFF57C00); const bg = Color(0xFFFFF8E1);
      return _NutritionGroup(label: '9–11 Bulan', note: 'Tekstur cincang halus, 3× makan + 1–2× snack.', color: c, bg: bg, icon: Icons.restaurant_rounded, menus: [
        _DayMenu(day: 'Senin', meals: [_Meal('Pagi', 'Nasi tim ayam + wortel cincang', Icons.wb_sunny_outlined), _Meal('Snack', 'Finger food: kukis oat + pisang', Icons.fastfood_outlined), _Meal('Siang', 'Tim ikan + brokoli + nasi lembek', Icons.lunch_dining_outlined), _Meal('Sore', 'Bubur + telur dadar cincang', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Selasa', meals: [_Meal('Pagi', 'Tim tahu + bayam + nasi lembek', Icons.wb_sunny_outlined), _Meal('Snack', 'Potongan pepaya + biscuit bayi', Icons.fastfood_outlined), _Meal('Siang', 'Tim daging sapi + kentang', Icons.lunch_dining_outlined), _Meal('Sore', 'Bubur kacang hijau', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Rabu', meals: [_Meal('Pagi', 'Nasi tim tempe + labu siam', Icons.wb_sunny_outlined), _Meal('Snack', 'Puding susu + potongan mangga', Icons.fastfood_outlined), _Meal('Siang', 'Tim ayam + jagung manis + nasi', Icons.lunch_dining_outlined), _Meal('Sore', 'Telur orak-arik + ubi kukus', Icons.nightlight_outlined)]),
      ]);
    } else if (m < 24) {
      const c = Color(0xFF1565C0); const bg = Color(0xFFE3F2FD);
      return _NutritionGroup(label: '12–23 Bulan', note: 'Makanan keluarga tekstur lunak, 3× makan + 2× snack.', color: c, bg: bg, icon: Icons.child_care_rounded, menus: [
        _DayMenu(day: 'Senin', meals: [_Meal('Pagi', 'Nasi + telur ceplok + sup sayur', Icons.wb_sunny_outlined), _Meal('Snack', 'Buah potong + yogurt', Icons.fastfood_outlined), _Meal('Siang', 'Nasi + ayam goreng + tumis bayam', Icons.lunch_dining_outlined), _Meal('Snack', 'Roti gandum + selai kacang', Icons.fastfood_outlined), _Meal('Malam', 'Nasi + ikan kukus + buncis', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Selasa', meals: [_Meal('Pagi', 'Bubur ayam + kerupuk + acar', Icons.wb_sunny_outlined), _Meal('Snack', 'Pisang + susu UHT', Icons.fastfood_outlined), _Meal('Siang', 'Nasi + tempe bacem + capcay', Icons.lunch_dining_outlined), _Meal('Snack', 'Ubi rebus + jus jeruk', Icons.fastfood_outlined), _Meal('Malam', 'Nasi + daging sapi + sayur asem', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Rabu', meals: [_Meal('Pagi', 'Roti panggang + telur + susu', Icons.wb_sunny_outlined), _Meal('Snack', 'Kacang rebus + air putih', Icons.fastfood_outlined), _Meal('Siang', 'Nasi + tahu goreng + tumis kangkung', Icons.lunch_dining_outlined), _Meal('Snack', 'Apel potong + keju', Icons.fastfood_outlined), _Meal('Malam', 'Nasi + sop ayam + perkedel', Icons.nightlight_outlined)]),
      ]);
    } else {
      const c = Color(0xFF558B2F); const bg = Color(0xFFF1F8E9);
      return _NutritionGroup(label: '≥ 24 Bulan', note: 'Makanan keluarga lengkap, 3× makan + 2× snack sehat.', color: c, bg: bg, icon: Icons.dinner_dining_rounded, menus: [
        _DayMenu(day: 'Senin', meals: [_Meal('Pagi', 'Nasi goreng telur + jus jeruk', Icons.wb_sunny_outlined), _Meal('Snack', 'Roti gandum + susu', Icons.fastfood_outlined), _Meal('Siang', 'Nasi + ikan bakar + lalapan', Icons.lunch_dining_outlined), _Meal('Snack', 'Buah campuran', Icons.fastfood_outlined), _Meal('Malam', 'Nasi + soto ayam + perkedel', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Selasa', meals: [_Meal('Pagi', 'Oatmeal susu + buah beri', Icons.wb_sunny_outlined), _Meal('Snack', 'Pisang + yogurt', Icons.fastfood_outlined), _Meal('Siang', 'Nasi + rendang + sayur bayam', Icons.lunch_dining_outlined), _Meal('Snack', 'Ubi kukus + teh tawar', Icons.fastfood_outlined), _Meal('Malam', 'Nasi + pepes tahu + bening bayam', Icons.nightlight_outlined)]),
        _DayMenu(day: 'Rabu', meals: [_Meal('Pagi', 'Mie rebus telur + sayuran', Icons.wb_sunny_outlined), _Meal('Snack', 'Alpukat + susu UHT', Icons.fastfood_outlined), _Meal('Siang', 'Nasi + ayam kecap + capcay', Icons.lunch_dining_outlined), _Meal('Snack', 'Kacang edamame kukus', Icons.fastfood_outlined), _Meal('Malam', 'Nasi + sup iga + tahu bacem', Icons.nightlight_outlined)]),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = _group;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(label: 'MENU GIZI SEIMBANG', accentColor: g.color),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: g.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: g.color.withValues(alpha: 0.2))),
          child: Row(
            children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: g.color.withValues(alpha: 0.15), shape: BoxShape.circle), child: Icon(g.icon, color: g.color, size: 20)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Usia ${g.label}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: g.color)),
                const SizedBox(height: 2),
                Text(g.note, style: TextStyle(fontSize: 11.5, color: g.color.withValues(alpha: 0.75), height: 1.4)),
              ])),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (g.menus.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE0E0E0))),
            child: Column(children: [
              Icon(Icons.water_drop_rounded, size: 40, color: g.color.withValues(alpha: 0.4)),
              const SizedBox(height: 10),
              Text('ASI Eksklusif', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: g.color)),
              const SizedBox(height: 4),
              const Text('Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: Color(0xFF888888))),
            ]),
          )
        else ...[
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: g.menus.length,
              itemBuilder: (ctx, i) {
                final sel = i == _activeDay;
                return GestureDetector(
                  onTap: () => setState(() => _activeDay = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(color: sel ? g.color : Colors.white, borderRadius: BorderRadius.circular(100), border: Border.all(color: sel ? g.color : const Color(0xFFE0E0E0))),
                    child: Center(child: Text(g.menus[i].day, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: sel ? Colors.white : const Color(0xFF888888)))),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFF0E0E8)), boxShadow: [BoxShadow(color: g.color.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))]),
            child: Column(children: g.menus[_activeDay].meals.asMap().entries.map((e) {
              final isLast = e.key == g.menus[_activeDay].meals.length - 1;
              final meal = e.value;
              return Column(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(children: [
                    Container(width: 34, height: 34, decoration: BoxDecoration(color: g.bg, borderRadius: BorderRadius.circular(10)), child: Icon(meal.icon, color: g.color, size: 17)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(meal.time, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: g.color, letterSpacing: 0.5)),
                      const SizedBox(height: 2),
                      Text(meal.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A0A12))),
                    ])),
                  ]),
                ),
                if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
              ]);
            }).toList()),
          ),
        ],
      ],
    );
  }
}

class _NutritionGroup {
  final String label, note;
  final List<_DayMenu> menus;
  final Color color, bg;
  final IconData icon;
  const _NutritionGroup({required this.label, required this.note, required this.menus, required this.color, required this.bg, required this.icon});
}

class _DayMenu {
  final String day;
  final List<_Meal> meals;
  const _DayMenu({required this.day, required this.meals});
}

class _Meal {
  final String time, name;
  final IconData icon;
  const _Meal(this.time, this.name, this.icon);
}