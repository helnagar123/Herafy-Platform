import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/herafy_logo.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/core/widgets/theme_toggle_button.dart';

/// Descriptor for a single bottom-navigation destination inside [RoleShellScaffold].
class RoleNavItem {
  /// Creates a [RoleNavItem].
  const RoleNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.moduleNote,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String moduleNote;
}

/// Shared flat `AndroidShell` layout matching `HERAFY_DESIGN_SYSTEM.md` §11
/// (`64px` bottom nav, `1px` borders, terracotta active indicator) with full
/// Light / Warm Dark Mode support and downward `CurtainReveal` tab transitions.
class RoleShellScaffold extends StatefulWidget {
  /// Creates a [RoleShellScaffold].
  const RoleShellScaffold({
    super.key,
    required this.roleLabel,
    required this.userEmail,
    required this.items,
    required this.onLogout,
    this.userPhone = '',
    this.userDisplayName,
    this.onToggleTheme,
  });

  final String roleLabel;
  final String userEmail;
  final String userPhone;
  final String? userDisplayName;
  final List<RoleNavItem> items;
  final VoidCallback onLogout;
  final VoidCallback? onToggleTheme;

  @override
  State<RoleShellScaffold> createState() => _RoleShellScaffoldState();
}

class _RoleShellScaffoldState extends State<RoleShellScaffold> {
  int _selectedIndex = 0;

  bool get _isAccountTab => _selectedIndex == widget.items.length - 1;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final currentItem = widget.items[_selectedIndex];

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: _selectedIndex == 0
            ? Row(
                children: [
                  const HerafyLogo(size: HerafyLogoSize.compact),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryLight,
                        borderRadius: BorderRadius.circular(
                          AppConstants.badgeRadius,
                        ),
                      ),
                      child: Text(
                        widget.roleLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: colors.primaryAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Text(currentItem.label),
        actions: [
          if (widget.onToggleTheme != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: ThemeToggleButton(onToggle: widget.onToggleTheme!),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.maxFormWidth,
              ),
              child: KeyedSubtree(
                key: ValueKey<int>(_selectedIndex),
                child: CurtainReveal(
                  duration: const Duration(milliseconds: 280),
                  slideBeginY: -0.05,
                  child: _isAccountTab
                      ? _AccountTabPlaceholder(
                          roleLabel: widget.roleLabel,
                          userEmail: widget.userEmail,
                          userPhone: widget.userPhone,
                          userDisplayName: widget.userDisplayName,
                          onLogout: widget.onLogout,
                        )
                      : _FeatureTabPlaceholder(
                          item: currentItem,
                          roleLabel: widget.roleLabel,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: AppConstants.bottomNavHeight,
            child: Row(
              children: List<Widget>.generate(widget.items.length, (int index) {
                final item = widget.items[index];
                final isSelected = index == _selectedIndex;
                return Expanded(
                  child: Semantics(
                    selected: isSelected,
                    button: true,
                    label: item.label,
                    child: InkWell(
                      key: Key('shell_tab_$index'),
                      onTap: () {
                        setState(() {
                          _selectedIndex = index;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 6,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: AppConstants.animationDuration,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colors.primaryTint
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.buttonRadius,
                                ),
                              ),
                              child: Icon(
                                isSelected ? item.activeIcon : item.icon,
                                size: 22,
                                color: isSelected
                                    ? colors.primaryAccent
                                    : colors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? colors.primaryAccent
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTabPlaceholder extends StatelessWidget {
  const _FeatureTabPlaceholder({required this.item, required this.roleLabel});

  final RoleNavItem item;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colors.archHeaderBg,
            borderRadius: BorderRadius.circular(AppConstants.cardRadius),
            border: Border.all(
              color: colors.archHeaderAccent.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                ),
                child: Icon(item.activeIcon, color: colors.onPrimary, size: 22),
              ),
              const SizedBox(height: 14),
              Text(
                item.label,
                style: AppTextStyles.heading2.copyWith(color: colors.onPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                item.moduleNote,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.onPrimary.withValues(alpha: 0.88),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: colors.success,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'مساحة عمل: $roleLabel · جلسة مصادقة نشطة',
                    style: AppTextStyles.caption.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountTabPlaceholder extends StatelessWidget {
  const _AccountTabPlaceholder({
    required this.roleLabel,
    required this.userEmail,
    required this.userPhone,
    required this.onLogout,
    this.userDisplayName,
  });

  final String roleLabel;
  final String userEmail;
  final String userPhone;
  final String? userDisplayName;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final contactText = userEmail.trim().isNotEmpty ? userEmail : userPhone;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: colors.primaryTint,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(
                      AppConstants.cardRadius,
                    ),
                  ),
                  child: Icon(
                    Icons.person_outline,
                    color: colors.primaryAccent,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (userDisplayName != null &&
                                userDisplayName!.trim().isNotEmpty)
                            ? userDisplayName!
                            : roleLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.heading3.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      if (contactText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            contactText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(
                            AppConstants.badgeRadius,
                          ),
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: Text(
                          roleLabel,
                          style: AppTextStyles.caption.copyWith(
                            color: colors.primaryAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          key: const Key('shell_logout_btn'),
          label: 'تسجيل الخروج',
          icon: Icons.logout,
          variant: PrimaryButtonVariant.outline,
          onPressed: onLogout,
        ),
      ],
    );
  }
}
