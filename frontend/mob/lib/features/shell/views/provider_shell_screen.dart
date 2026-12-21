import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/shell/widgets/role_shell_scaffold.dart';

/// Module 1 minimal Service Provider role navigation shell matching the 5-tab
/// Android bottom navigation from `HERAFY_DESIGN_SYSTEM.md` §11 and Warm Dark Mode.
class ProviderShellScreen extends StatelessWidget {
  /// Creates a [ProviderShellScreen].
  const ProviderShellScreen({
    super.key,
    required this.userEmail,
    required this.onLogout,
    this.userPhone = '',
    this.userDisplayName,
    this.onToggleTheme,
  });

  final String userEmail;
  final String userPhone;
  final String? userDisplayName;
  final VoidCallback onLogout;
  final VoidCallback? onToggleTheme;

  static const List<RoleNavItem> _tabs = <RoleNavItem>[
    RoleNavItem(
      label: 'الرئيسية',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      moduleNote: 'تم تسجيل دخولك بنجاح كمقدم خدمة. سيتم استكمال إعداد النشاط والملف المهني في Module 2.',
    ),
    RoleNavItem(
      label: 'الطلبات',
      icon: Icons.work_outline,
      activeIcon: Icons.work,
      moduleNote: 'استقبال طلبات العملاء سيتم تنفيذها ضمن Module 4 (Project Requests & Quotations).',
    ),
    RoleNavItem(
      label: 'عروض الأسعار',
      icon: Icons.description_outlined,
      activeIcon: Icons.description,
      moduleNote: 'تقديم ومتابعة عروض الأسعار ضمن Module 4 (Project Requests & Quotations).',
    ),
    RoleNavItem(
      label: 'أعمالي',
      icon: Icons.handyman_outlined,
      activeIcon: Icons.handyman,
      moduleNote: 'إدارة معرض الأعمال والمشاريع ضمن Module 8 و Module 10.',
    ),
    RoleNavItem(
      label: 'حسابي',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      moduleNote: 'إدارة الملف المهني والتوثيق ضمن Module 2 (User Management, Onboarding & Profiles).',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return RoleShellScaffold(
      key: const Key('provider_shell_scaffold'),
      roleLabel: 'حساب مقدم خدمة',
      userEmail: userEmail,
      userPhone: userPhone,
      userDisplayName: userDisplayName,
      items: _tabs,
      onLogout: onLogout,
      onToggleTheme: onToggleTheme,
    );
  }
}
