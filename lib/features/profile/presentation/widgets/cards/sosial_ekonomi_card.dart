import 'package:flutter/material.dart';
import '../common/rounded_card.dart';
import '../common/info_row.dart';
import 'ekon_mini_card.dart';

/// Card data sosial ekonomi.
class SosialEkonomiCard extends StatelessWidget {
  final String? education;
  final String? occupation;
  final String? incomeRange;

  const SosialEkonomiCard({
    super.key,
    this.education,
    this.occupation,
    this.incomeRange,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RoundedCard(
          children: [
            InfoRow(
              iconBg: const Color(0xFFE8F5E9),
              iconColor: const Color(0xFF388E3C),
              icon: Icons.school_rounded,
              label: 'Pendidikan Terakhir',
              value: education ?? '-',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: EkonMiniCard(
                icon: Icons.work_outline_rounded,
                label: 'Pekerjaan',
                value: occupation ?? '-',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: EkonMiniCard(
                icon: Icons.payments_outlined,
                label: 'Penghasilan',
                value: incomeRange ?? '-',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
