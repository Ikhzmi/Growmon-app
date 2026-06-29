import 'package:flutter/material.dart';

/// Card dengan border rounded.
class RoundedCard extends StatelessWidget {
  final List<Widget> children;

  const RoundedCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0D8E8)),
      ),
      child: Column(children: children),
    );
  }
}
