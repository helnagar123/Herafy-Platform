import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/shell/widgets/role_shell_scaffold.dart';

/// Module 1 minimal Client role navigation shell matching the 5-tab Android
/// bottom navigation from `HERAFY_DESIGN_SYSTEM.md` §11 and Warm Dark Mode.
class ClientShellScreen extends StatelessWidget {
  /// Creates a [ClientShellScreen].
  const ClientShellScreen({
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
      moduleNote: 'تم تسجيل دخولك بنجاح كعميل. سيتم بناء شاشة الرئيسية الكاملة في المراحل التالية.',
    ),
    RoleNavItem(
      label: 'الخدمات',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view,
      moduleNote: 'تصفح الخدمات والبحث سيتم تنفيذها ضمن Module 3 (Services, Categories & Search).',
    ),
    RoleNavItem(
      label: 'طلباتي',
      icon: Icons.description_outlined,
      activeIcon: Icons.description,
      moduleNote: 'إدارة طلبات المشاريع وعروض الأسعار ضمن Module 4 (Project Requests & Quotations).',
    ),
    RoleNavItem(
      label: 'حاسبة التكلفة',
      icon: Icons.calculate_outlined,
      activeIcon: Icons.calculate,
      moduleNote:
          'حاسبة تكلفة التشطيب بالذكاء الاصطناعي ضمن Module 5 (AI Calculator).',
    ),
    RoleNavItem(
      label: 'حسابي',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      moduleNote: 'إدارة الملف الشخصي ضمن Module 2 (User Management, Onboarding & Profiles).',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return RoleShellScaffold(
      key: const Key('client_shell_scaffold'),
      roleLabel: 'حساب عميل',
      userEmail: userEmail,
      userPhone: userPhone,
      userDisplayName: userDisplayName,
      items: _tabs,
      onLogout: onLogout,
      onToggleTheme: onToggleTheme,
    );
  }
}
