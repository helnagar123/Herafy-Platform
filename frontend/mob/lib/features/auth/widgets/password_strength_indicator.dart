import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/utils/validators.dart';

/// Immutable evaluation snapshot for password complexity aligned with Backend
/// ASP.NET Identity rules (`>= 8` chars, uppercase, lowercase, digit).
class PasswordStrengthResult {
  /// Evaluates [password] against the 4 Backend complexity rules.
  factory PasswordStrengthResult.evaluate(String password) {
    final normalized = Validators.normalizeDigits(password);
    final hasMinLength = normalized.length >= AppConstants.minPasswordLength;
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(normalized);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(normalized);
    final hasDigit = RegExp(r'[0-9]').hasMatch(normalized);

    final metCount =
        (hasMinLength ? 1 : 0) +
        (hasUppercase ? 1 : 0) +
        (hasLowercase ? 1 : 0) +
        (hasDigit ? 1 : 0);

    return PasswordStrengthResult._(
      isEmpty: password.isEmpty,
      hasMinLength: hasMinLength,
      hasUppercase: hasUppercase,
      hasLowercase: hasLowercase,
      hasDigit: hasDigit,
      metCount: metCount,
    );
  }

  const PasswordStrengthResult._({
    required this.isEmpty,
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.metCount,
  });

  final bool isEmpty;
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final int metCount;

  /// Normalized fill ratio (`0.0` to `1.0`) for the strength progress bar.
  double get progress => isEmpty ? 0.0 : (metCount / 4.0);

  /// Arabic strength label reflecting how many rules are satisfied.
  String get arabicLabel {
    if (isEmpty) return 'أدخل كلمة المرور';
    return switch (metCount) {
      <= 1 => 'ضعيفة',
      2 => 'متوسطة',
      3 => 'جيدة',
      _ => 'قوية',
    };
  }
}

/// Live password strength meter and 4-rule requirements checklist card
/// matching Herafy Light & Warm Dark Mode tokens.
class PasswordStrengthIndicator extends StatelessWidget {
  /// Creates a [PasswordStrengthIndicator] observing [password].
  const PasswordStrengthIndicator({super.key, required this.password});

  /// Current value of the password input field.
  final String password;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final result = PasswordStrengthResult.evaluate(password);

    final Color strengthColor = result.isEmpty
        ? colors.textMuted
        : switch (result.metCount) {
            <= 1 => colors.error,
            2 => colors.warning,
            3 => colors.primaryAccent,
            _ => colors.success,
          };

    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);

    return Container(
      key: const Key('password_strength_card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(
          color: result.metCount == 4
              ? colors.success.withValues(alpha: 0.45)
              : colors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'قوة كلمة المرور:',
                  style: AppTextStyles.caption.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AnimatedDefaultTextStyle(
                duration: animDuration,
                style: AppTextStyles.caption.copyWith(
                  color: strengthColor,
                  fontWeight: FontWeight.w700,
                ),
                child: Text(
                  result.arabicLabel,
                  key: const Key('password_strength_label'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 6,
              color: colors.border,
              alignment: AlignmentDirectional.centerStart,
              child: AnimatedFractionallySizedBox(
                duration: animDuration,
                curve: Curves.easeOutCubic,
                widthFactor: result.progress,
                child: AnimatedContainer(
                  duration: animDuration,
                  curve: Curves.easeOutCubic,
                  height: 6,
                  decoration: BoxDecoration(
                    color: strengthColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final items = <_PasswordRuleItem>[
                _PasswordRuleItem(
                  key: const Key('pw_rule_length'),
                  label: '8 أحرف على الأقل',
                  met: result.hasMinLength,
                  duration: animDuration,
                ),
                _PasswordRuleItem(
                  key: const Key('pw_rule_lowercase'),
                  label: 'حرف إنجليزي صغير (a-z)',
                  met: result.hasLowercase,
                  duration: animDuration,
                ),
                _PasswordRuleItem(
                  key: const Key('pw_rule_uppercase'),
                  label: 'حرف إنجليزي كبير (A-Z)',
                  met: result.hasUppercase,
                  duration: animDuration,
                ),
                _PasswordRuleItem(
                  key: const Key('pw_rule_digit'),
                  label: 'رقم واحد على الأقل (0-9)',
                  met: result.hasDigit,
                  duration: animDuration,
                ),
              ];

              if (constraints.maxWidth < 250) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      items[i],
                      if (i < items.length - 1) const SizedBox(height: 8),
                    ],
                  ],
                );
              }

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: items[0]),
                      const SizedBox(width: 10),
                      Expanded(child: items[1]),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: items[2]),
                      const SizedBox(width: 10),
                      Expanded(child: items[3]),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PasswordRuleItem extends StatelessWidget {
  const _PasswordRuleItem({
    super.key,
    required this.label,
    required this.met,
    required this.duration,
  });

  final String label;
  final bool met;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: met ? colors.success : colors.surface,
            border: Border.all(
              color: met ? colors.success : colors.textMuted,
              width: 1.4,
            ),
          ),
          child: AnimatedScale(
            duration: duration,
            scale: met ? 1.0 : 0.0,
            child: Icon(Icons.check_rounded, size: 12, color: colors.onPrimary),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: AnimatedDefaultTextStyle(
            duration: duration,
            style: AppTextStyles.caption.copyWith(
              fontSize: 12,
              color: met ? colors.success : colors.textSecondary,
              fontWeight: met ? FontWeight.w600 : FontWeight.w500,
            ),
            child: Text(label),
          ),
        ),
      ],
    );
  }
}
