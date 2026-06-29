import 'package:flutter/material.dart';
import '../../../../../core/utils/avatar_utils.dart';

/// Avatar untuk profile.
class ProfileAvatar extends StatelessWidget {
  final String? photoUrl;
  final double size;

  const ProfileAvatar({super.key, required this.photoUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _avatarFallback(size),
              )
            : _avatarFallback(size),
      ),
    );
  }

  Widget _avatarFallback(double size) => AvatarUtils.momAvatar(
        width: size,
        height: size,
        placeholder: Container(
          color: const Color(0xFFFCE4EC),
          child: Icon(
            Icons.person_rounded,
            color: const Color(0xFF880E4F),
            size: size * 0.55,
          ),
        ),
      );
}
