import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final IconData? prefixIcon;
  final Widget? suffixWidget;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final int? maxLines;
  final int? minLines;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final FocusNode? focusNode;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputAction? textInputAction;
  final String? errorText;

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.prefixIcon,
    this.suffixWidget,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.minLines,
    this.inputFormatters,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.textInputAction,
    this.errorText,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField>
    with SingleTickerProviderStateMixin {
  bool _isFocused = false;
  bool _obscure = true;
  String? _errorText;
  late AnimationController _errorAnimController;
  late Animation<double> _errorAnim;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
    _errorAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _errorAnim = CurvedAnimation(parent: _errorAnimController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _errorAnimController.dispose();
    super.dispose();
  }

  void _setError(String? err) {
    if (err != null && err.isNotEmpty) {
      _errorAnimController.forward(from: 0);
    } else {
      _errorAnimController.reverse();
    }
    setState(() => _errorText = err);
  }

  Widget? get _effectiveSuffix {
    // Priority: suffixIcon > suffixWidget (show/hide built-in if obscureText)
    if (widget.suffixIcon != null) return widget.suffixIcon;
    if (widget.obscureText) {
      return GestureDetector(
        onTap: () => setState(() => _obscure = !_obscure),
        child: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: AppColors.textHint,
          size: 20,
        ),
      );
    }
    final effectiveError = widget.errorText ?? _errorText;
    final hasError = effectiveError != null && effectiveError.isNotEmpty;
    if (hasError) return const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20);
    return widget.suffixWidget;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveError = widget.errorText ?? _errorText;
    final hasError = effectiveError != null && effectiveError.isNotEmpty;

    Color borderColor = AppColors.border;
    if (_isFocused) borderColor = AppColors.primary;
    if (hasError) borderColor = AppColors.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: widget.enabled ? AppColors.surfaceAlt : const Color(0xFFF5EFF2),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: borderColor,
              width: _isFocused || hasError ? 2 : 1,
            ),
          ),
          child: Focus(
            onFocusChange: (focused) => setState(() => _isFocused = focused),
            child: TextFormField(
              controller: widget.controller,
              obscureText: widget.obscureText ? _obscure : false,
              keyboardType: widget.keyboardType,
              maxLines: widget.obscureText ? 1 : widget.maxLines,
              minLines: widget.minLines,
              inputFormatters: widget.inputFormatters,
              enabled: widget.enabled,
              readOnly: widget.readOnly,
              focusNode: widget.focusNode,
              textInputAction: widget.textInputAction,
              onTap: widget.onTap,
              onChanged: widget.onChanged,
              onFieldSubmitted: widget.onFieldSubmitted,
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: widget.hint,
                labelStyle: AppTypography.labelLarge.copyWith(
                  color: _isFocused ? AppColors.primary : AppColors.textSecondary,
                ),
                hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
                prefixIcon: widget.prefixIcon != null
                    ? Icon(widget.prefixIcon,
                        color: _isFocused ? AppColors.primary : AppColors.textHint, size: 20)
                    : null,
                suffixIcon: _effectiveSuffix,
                filled: true,
                fillColor: Colors.transparent,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                errorText: null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
              validator: (val) {
                final err = widget.validator?.call(val);
                WidgetsBinding.instance.addPostFrameCallback((_) => _setError(err));
                return null;
              },
            ),
          ),
        ),
        FadeTransition(
          opacity: _errorAnim,
          child: SizeTransition(
            sizeFactor: _errorAnim,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs, left: AppSpacing.sm),
              child: Text(
                effectiveError ?? '',
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
