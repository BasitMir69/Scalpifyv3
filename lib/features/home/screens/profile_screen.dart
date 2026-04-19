import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_router.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final accountName = auth.user?.name.trim() ?? '';
    final userName = accountName.isNotEmpty
        ? accountName
        : (auth.user?.email.split('@').first ?? 'User');
    final email = auth.user?.email ?? '';
    final themeProvider = context.watch<ThemeProvider>();
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final effectiveDark = themeProvider.themeMode == ThemeMode.dark ||
        (themeProvider.themeMode == ThemeMode.system &&
            Theme.of(context).brightness == Brightness.dark);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Profile',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          onPressed: () {
            try {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            } catch (_) {
              context.go(AppRoutes.home);
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: scheme.onSurface.withValues(alpha: 0.09)),
            ),
            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.onSurface.withValues(alpha: 0.08),
                  ),
                  child: Icon(
                    Icons.person,
                    color: scheme.onSurface.withValues(alpha: 0.7),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: scheme.onSurface.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.edit_outlined,
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _SectionTitle('Account'),
          _MenuCard(items: [
            _MenuItem(
              icon: Icons.person_outline,
              label: 'Edit Account',
              onTap: () => context.push(AppRoutes.editAccount),
            ),
            _MenuItem(
              icon: Icons.language,
              label: 'Language',
              onTap: () => context.push(AppRoutes.language),
            ),
            _MenuItem(
              icon: Icons.lock_outline,
              label: 'Change Password',
              onTap: () => context.push(AppRoutes.changePassword),
            ),
            _MenuItem(
              icon: Icons.dark_mode_outlined,
              label: 'Dark Mode',
              trailing: Switch(
                value: effectiveDark,
                onChanged: (value) => themeProvider.setThemeMode(
                  value ? ThemeMode.dark : ThemeMode.light,
                ),
              ),
              onTap: () => context.push(AppRoutes.appearance),
            ),
          ]),
          const SizedBox(height: 14),
          const _SectionTitle('Support'),
          _MenuCard(items: [
            _MenuItem(
              icon: Icons.help_outline,
              label: 'Help & Support',
              onTap: () => context.push(AppRoutes.helpSupport),
            ),
            _MenuItem(
              icon: Icons.contact_support_outlined,
              label: 'FAQ',
              onTap: () => context.push(AppRoutes.faq),
            ),
          ]),
          const SizedBox(height: 14),
          const _SectionTitle('Legal'),
          _MenuCard(items: [
            _MenuItem(
              icon: Icons.description_outlined,
              label: 'Terms & Conditions',
              onTap: () => context.push(AppRoutes.terms),
            ),
            _MenuItem(
              icon: Icons.verified_user_outlined,
              label: 'Privacy Policy',
              onTap: () => context.push(AppRoutes.privacy),
            ),
          ]),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () async {
                await context.read<AuthProvider>().signOut();
                if (!context.mounted) return;
                context.go(AppRoutes.signIn);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD14B57),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Sign Out',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: scheme.onSurface.withValues(alpha: 0.65),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.onSurface.withValues(alpha: 0.09)),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final showDivider = index != items.length - 1;
          return Column(
            children: [
              ListTile(
                minVerticalPadding: 2,
                leading: Icon(
                  item.icon,
                  color: scheme.onSurface.withValues(alpha: 0.72),
                ),
                title: Text(
                  item.label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
                trailing:
                    item.trailing ?? const Icon(Icons.chevron_right_rounded),
                onTap: item.onTap,
              ),
              if (showDivider)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Divider(
                      height: 1,
                      color: scheme.onSurface.withValues(alpha: 0.1)),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
}
