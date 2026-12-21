import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Mutually exclusive Client vs Service Provider radio card selector aligned
/// with prototype `02 المصادقة` Registration screen and Light / Warm Dark Mode.
class RoleSelector extends StatelessWidget {
  /// Creates a [RoleSelector].
  const RoleSelector({
    super.key,
    required this.selectedRole,
    required this.onChanged,
    this.enabled = true,
  });

  final UserRole selectedRole;
  final ValueChanged<UserRole> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: 'نوع الحساب',
            style: AppTextStyles.label.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
            children: [
              TextSpan(
                text: ' *',
                style: TextStyle(color: colors.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _RoleOptionCard(
          key: const Key('role_card_client'),
          icon: Icons.home_work_outlined,
          title: 'حساب عميل (صاحب شقة / منزل)',
          description:
              'لطلب خدمات التشطيب ومقارنة عروض الأسعار واستخدام حاسبة التكلفة',
          selected: selectedRole == UserRole.client,
          enabled: enabled,
          onTap: () => onChanged(UserRole.client),
        ),
        const SizedBox(height: 10),
        _RoleOptionCard(
          key: const Key('role_card_provider'),
          icon: Icons.handyman_outlined,
          title: 'حساب مقدم خدمة (حرفي أو مقاول)',
          description: 'لاستقبال الطلبات وتقديم عروض الأسعار وإدارة معرض الأعمال (يتم تحديد التخصص لاحقاً)',
          selected: selectedRole == UserRole.serviceProvider,
          enabled: enabled,
          onTap: () => onChanged(UserRole.serviceProvider),
        ),
      ],
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  const _RoleOptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      enabled: enabled,
      label: title,
      child: Material(
        color: selected ? colors.primaryTint : colors.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          child: AnimatedContainer(
            duration: AppConstants.animationDuration,
            curve: Curves.easeOutCubic,
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.cardRadius),
              border: Border.all(
                color: selected ? colors.primaryAccent : colors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: AppConstants.animationDuration,
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? colors.primaryLight : colors.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: selected
                        ? colors.primaryAccent
                        : colors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: AppTextStyles.caption.copyWith(
                          color: colors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: _RadioIndicator(selected: selected),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return AnimatedContainer(
      duration: AppConstants.animationDuration,
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surface,
        border: Border.all(
          color: selected ? colors.primaryAccent : colors.textMuted,
          width: selected ? 2 : 1.5,
        ),
      ),
      child: AnimatedScale(
        duration: AppConstants.animationDuration,
        scale: selected ? 1.0 : 0.0,
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primaryAccent,
          ),
        ),
      ),
    );
  }
}
