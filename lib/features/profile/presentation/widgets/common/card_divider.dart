import 'package:flutter/material.dart';

/// Divider untuk dalam card.
class CardDivider extends StatelessWidget {
  const CardDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 0.5,
      color: Color(0xFFFAF0F5),
      indent: 16,
      endIndent: 16,
    );
  }
}
