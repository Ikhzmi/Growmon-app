import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Badge imunisasi dengan animasi scale dan warna.
class ImmunizationBadge extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isDone;
  final int delay;

  const ImmunizationBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.isDone,
    this.delay = 0,
  });

  @override
  State<ImmunizationBadge> createState() => _ImmunizationBadgeState();
}

class _ImmunizationBadgeState extends State<ImmunizationBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: widget.isDone ? AppColors.sage.withValues(alpha: 0.3) : AppColors.bgScreen,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isDone ? AppColors.sageDark : AppColors.divider,
            width: widget.isDone ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, color: widget.isDone ? AppColors.sageDark : AppColors.inkLight, size: 20),
            const SizedBox(height: 4),
            Text(widget.label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: widget.isDone ? AppColors.sageDark : AppColors.inkLight)),
          ],
        ),
      ),
    );
  }
}