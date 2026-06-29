import 'package:flutter/material.dart';
import 'mpasi_card.dart';

/// Widget kartu resep MPASI yang bisa diekspand.
class MpasiCardWidget extends StatefulWidget {
  final MpasiCard card;
  const MpasiCardWidget({super.key, required this.card});
  @override
  State<MpasiCardWidget> createState() => _MpasiCardWidgetState();
}

class _MpasiCardWidgetState extends State<MpasiCardWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.card;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 230,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: c.color.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: c.bg,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(c.icon, color: c.color, size: 20),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.bg,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              c.stage,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: c.color,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            c.title,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A0A12),
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 12, color: Color(0xFF888888)),
                    const SizedBox(width: 4),
                    Text(c.duration, style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                    const SizedBox(width: 10),
                    const Icon(Icons.bar_chart_rounded, size: 12, color: Color(0xFF888888)),
                    const SizedBox(width: 4),
                    Text(c.difficulty, style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF0E0E8)),
                const SizedBox(height: 10),
                ...c.steps
                    .take(_expanded ? c.steps.length : 2)
                    .toList()
                    .asMap()
                    .entries
                    .map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              margin: const EdgeInsets.only(right: 6, top: 1),
                              decoration: BoxDecoration(
                                color: c.bg,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${e.key + 1}',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: c.color),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                e.value,
                                style: const TextStyle(fontSize: 11.5, color: Color(0xFF4A2030), height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Text(
                          _expanded ? 'Sembunyikan' : 'Lihat semua langkah',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.color),
                        ),
                        Icon(
                          _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                          size: 14,
                          color: c.color,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(10)),
                  child: Text(c.nutrition, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: c.color)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}