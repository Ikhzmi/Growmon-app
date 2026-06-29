import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Popup sukses dengan animasi scale dan rotate.
class SuccessPopup extends StatefulWidget {
  final String? childName;
  final String? title;
  final String? subtitle;
  final String? message;
  final IconData? icon;
  final VoidCallback onDismiss;

  const SuccessPopup({
    super.key,
    this.childName,
    this.title,
    this.subtitle,
    this.message,
    this.icon,
    required this.onDismiss,
  });

  String get _effectiveTitle => title ?? (childName != null ? 'Anak Ditambahkan!' : 'Berhasil!');
  String get _effectiveMessage => message ?? subtitle ?? '';
  IconData get _effectiveIcon => icon ?? (childName != null ? Icons.child_care_rounded : Icons.check_circle_rounded);
  bool get _isChildAdded => childName != null && title == null && message == null && subtitle == null;

  @override
  State<SuccessPopup> createState() => _SuccessPopupState();
}

class _SuccessPopupState extends State<SuccessPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _checkAnim;
  late Animation<double> _rotateAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.7, curve: Curves.elasticOut)),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.3, curve: Curves.easeOut)),
    );

    _checkAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.9, curve: Curves.fastOutSlowIn)),
    );

    _rotateAnim = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.8, curve: Curves.elasticOut)),
    );

    _controller.forward();
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.rotate(
            angle: _rotateAnim.value,
            child: ScaleTransition(scale: _scaleAnim, child: child),
          );
        },
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppColors.primaryContainer, width: 1.5),
              boxShadow: [
                BoxShadow(color: AppColors.primary.withValues(alpha: 0.18), blurRadius: 36, offset: const Offset(0, 16)),
                BoxShadow(color: Colors.white.withValues(alpha: 0.9), blurRadius: 0, spreadRadius: -2),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -8, left: 40,
                  child: AnimatedBuilder(
                    animation: _checkAnim,
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _checkAnim.value,
                        child: const Icon(Icons.auto_awesome, color: Color(0xFFFFB1C2), size: 16),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 24, right: 36,
                  child: AnimatedBuilder(
                    animation: _checkAnim,
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _checkAnim.value,
                        child: const Icon(Icons.star_rounded, color: Color(0xFFFFD54F), size: 14),
                      );
                    },
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _checkAnim,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [const Color(0xFFFF8DA1), AppColors.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 2),
                            ),
                            child: Icon(widget._effectiveIcon, size: 46, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      widget._effectiveTitle,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                        letterSpacing: -0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    if (widget._isChildAdded)
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 14,
                            color: AppColors.inkLight,
                            height: 1.5,
                          ),
                          children: [
                            TextSpan(
                              text: widget.childName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            const TextSpan(
                              text: ' berhasil ditambahkan.\nMulai pantau tumbuh kembangnya!',
                            ),
                          ],
                        ),
                      )
                    else
                      Text(
                        widget._effectiveMessage,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14,
                          color: AppColors.inkLight,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _checkAnim,
                      builder: (context, child) {
                        return Container(
                          height: 5,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _checkAnim.value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [const Color(0xFFFF8DA1), AppColors.primary],
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 6, offset: const Offset(0, 2)),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: widget.onDismiss,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}