import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';

/// Reusable Herafy text form field with explicit RTL label, optional required
/// asterisk, helper text, error state, password visibility toggle, optional
/// LTR content isolation, and full Light / Warm Dark theme awareness.
class AppTextField extends StatefulWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.isRequired = false,
    this.isPassword = false,
    this.forceLtr = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLength,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final bool isRequired;
  final bool isPassword;
  final bool forceLtr;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  void _toggleVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final isDark = context.isDarkMode;

    final baseStyle = AppTextStyles.bodyMedium.copyWith(
      color: colors.textPrimary,
    );
    final textStyle = widget.forceLtr
        ? baseStyle.copyWith(
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          )
        : baseStyle;

    final suffixIcon = widget.isPassword
        ? IconButton(
            onPressed: widget.enabled ? _toggleVisibility : null,
            tooltip: _obscureText ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
            icon: Icon(
              _obscureText
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 20,
              color: colors.textSecondary,
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: widget.label,
            style: AppTextStyles.label.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
            children: [
              if (widget.isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: colors.error),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          obscureText: widget.isPassword && _obscureText,
          textDirection: widget.forceLtr ? TextDirection.ltr : null,
          textAlign: widget.forceLtr ? TextAlign.left : TextAlign.start,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          maxLength: widget.maxLength,
          autofillHints: widget.autofillHints,
          style: textStyle,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintTextDirection: widget.forceLtr ? TextDirection.ltr : null,
            helperText: widget.helperText,
            helperMaxLines: 2,
            errorText: widget.errorText,
            counterText: '',
            fillColor: widget.enabled
                ? (isDark ? colors.background : colors.surface)
                : colors.surfaceMuted,
            prefixIcon: widget.prefixIcon != null
                ? Icon(widget.prefixIcon, size: 20, color: colors.textSecondary)
                : null,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}
