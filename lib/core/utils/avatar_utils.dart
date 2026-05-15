import 'package:flutter/material.dart';

/// Avatar asset utility.
///
/// Avatar files:
/// - Children (age-based): assets/images/avatar/0-6.png, 6-9.png, 9-12.png,
///   12-15.png, 15-18.png, 18-21.png
/// - Mom (default bunda): assets/images/avatar/mom.png
class AvatarUtils {
  AvatarUtils._();

  static const String _basePath = 'assets/images/avatar/';

  /// Returns child avatar asset path based on age in months.
  /// Falls back to the oldest bracket if age > 21 months.
  static String getChildAvatarPath(int ageMonths) {
    if (ageMonths <= 6) return '${_basePath}0-6.png';
    if (ageMonths <= 9) return '${_basePath}6-9.png';
    if (ageMonths <= 12) return '${_basePath}9-12.png';
    if (ageMonths <= 15) return '${_basePath}12-15.png';
    if (ageMonths <= 18) return '${_basePath}15-18.png';
    return '${_basePath}18-21.png';
  }

  /// Returns mom/bunda default avatar asset path.
  static String getMomAvatarPath() => '${_basePath}mom.png';

  /// Returns a child avatar as Image widget.
  static Widget childAvatar({
    required int ageMonths,
    double? width,
    double? height,
    Widget? placeholder,
    Color? color,
    BoxFit fit = BoxFit.cover,
  }) {
    return Image.asset(
      getChildAvatarPath(ageMonths),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) =>
          placeholder ??
          Container(
            width: width,
            height: height,
            color: const Color(0xFFFCE4EC),
            child: const Icon(Icons.child_care_rounded,
                color: Color(0xFF880E4F)),
          ),
    );
  }

  /// Returns mom/bunda avatar as Image widget.
  static Widget momAvatar({
    double? width,
    double? height,
    Widget? placeholder,
    BoxFit fit = BoxFit.cover,
  }) {
    return Image.asset(
      getMomAvatarPath(),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) =>
          placeholder ??
          Container(
            width: width,
            height: height,
            color: const Color(0xFFFCE4EC),
            child: const Icon(Icons.person_rounded,
                color: Color(0xFF880E4F)),
          ),
    );
  }
}