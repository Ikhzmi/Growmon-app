import 'package:flutter/material.dart';
import '../../data/models/tip.dart';

class TipsHariIniCard extends StatefulWidget {
  const TipsHariIniCard({super.key});

  @override
  State<TipsHariIniCard> createState() => _TipsHariIniCardState();
}

class _TipsHariIniCardState extends State<TipsHariIniCard> {
  late int _dayIndex;
  late int _idx;

  @override
  void initState() {
    super.initState();
    _dayIndex = (DateTime.now().weekday - 1) % 7;
    _idx = 0;
  }

  @override
  Widget build(BuildContext context) {
    final todayTips = [
      kWeeklyTips[_dayIndex * 3],
      kWeeklyTips[_dayIndex * 3 + 1],
      kWeeklyTips[_dayIndex * 3 + 2],
    ];
    final tip = todayTips[_idx];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: const Color(0xFF1A0A12),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'TIPS HARI INI',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF5C3A4A),
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => _idx = (_idx + 1) % 3),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A0A12),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF880E4F).withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: -10,
                  child: Icon(
                    tip.icon,
                    size: 90,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tip.tagBg,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            tip.tag.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: tip.tagColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Tips ${_idx + 1}/3',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.4),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.touch_app_rounded,
                          size: 12,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tip.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.25,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tip.body,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.65),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ...List.generate(
                          3,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: i == _idx ? 20 : 5,
                            height: 5,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color:
                                  i == _idx
                                      ? const Color(0xFFE91E8C)
                                      : Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Ketuk untuk tip berikutnya',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
