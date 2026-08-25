import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/constants/route_names.dart';
import '../common/rounded_card.dart';
import '../common/card_divider.dart';
import '../common/info_row.dart';

/// Card pengaturan akun.
class AkunCard extends StatelessWidget {
  final BuildContext? context;
  final VoidCallback? onDeleteAccount;

  const AkunCard({
    super.key,
    this.context,
    this.onDeleteAccount,
  });

  @override
  Widget build(BuildContext context) {
    return RoundedCard(
      children: [
        InfoRow(
          iconBg: const Color(0xFFE3F2FD),
          iconColor: const Color(0xFF1976D2),
          icon: Icons.email_outlined,
          label: 'Akun',
          value: 'Ubah Email',
          onTap: () => context.push(Routes.changeEmail),
        ),
        const CardDivider(),
        InfoRow(
          iconBg: const Color(0xFFE3F2FD),
          iconColor: const Color(0xFF1976D2),
          icon: Icons.lock_outline_rounded,
          label: 'Keamanan',
          value: 'Ubah Kata Sandi',
          onTap: () => context.push(Routes.changePassword),
        ),
        const CardDivider(),
        InfoRow(
          iconBg: const Color(0xFFFFEBEE),
          iconColor: const Color(0xFFC62828),
          icon: Icons.delete_forever_rounded,
          label: 'Bahaya',
          value: 'Hapus Akun',
          valueColor: const Color(0xFFC62828),
          labelColor: const Color(0xFFC62828),
          onTap: onDeleteAccount,
        ),
      ],
    );
  }
}
