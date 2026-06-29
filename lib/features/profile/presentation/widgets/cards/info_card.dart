import 'package:flutter/material.dart';
import '../common/rounded_card.dart';
import '../common/card_divider.dart';
import '../common/info_row.dart';

/// Card info pribadi (nama, email, hp).
class InfoCard extends StatelessWidget {
  final String fullName;
  final String phone;
  final String? email;

  const InfoCard({
    super.key,
    required this.fullName,
    required this.phone,
    this.email,
  });

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      children: [
        InfoRow(
          iconBg: const Color(0xFFFCE4EC),
          iconColor: const Color(0xFF880E4F),
          icon: Icons.badge_outlined,
          label: 'Nama Lengkap',
          value: fullName.isEmpty ? '-' : fullName,
        ),
        const CardDivider(),
        InfoRow(
          iconBg: const Color(0xFFE3F2FD),
          iconColor: const Color(0xFF1976D2),
          icon: Icons.email_outlined,
          label: 'Email',
          value: email == null || email!.isEmpty ? '-' : email!,
        ),
        const CardDivider(),
        InfoRow(
          iconBg: const Color(0xFFF3E5F5),
          iconColor: const Color(0xFF8E24AA),
          icon: Icons.smartphone_rounded,
          label: 'No. HP',
          value: phone.isEmpty ? '-' : phone,
        ),
      ],
    );
  }
}
