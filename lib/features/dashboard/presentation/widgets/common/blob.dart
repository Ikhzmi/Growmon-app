import 'package:flutter/material.dart';

/// Blob/sphere decoration widget.
class Blob extends StatelessWidget {
  final double size;
  final Color color;

  const Blob({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}
