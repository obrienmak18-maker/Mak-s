import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_notifier.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppTheme.textPrimaryLight,
                ),
              ).animate().fadeIn(),
              const SizedBox(height: 24),
              _buildAccountSection(context, isDark, ref),
              const SizedBox(height: 20),
              _buildAppSection(context, isDark),
              const SizedBox(height: 20),
              _buildSupportSection(context, isDark),
              const SizedBox(height: 20,
              ),
              _buildLogoutButton(context, ref, isDark).animate().fadeIn(delay: 400.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        ),
      ),
    );
  }

  Widget _buildAccountSection(BuildContext context, bool isDark, WidgetRef ref) {
    final user = ref.watch(userProfileProvider);
    final displayName = user.valueOrNull?.displayName ?? 'User';
    final email = user.valueOrNull?.email ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('ACCOUNT', isDark),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.person_outline_rounded,
                title: 'Profile',
                subtitle: displayName,
                onTap: () => context.go('/profile'),
                isDark: isDark,
                showChevron: true,
              ),
              _buildDivider(isDark),
              _MenuTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                subtitle: 'Manage notifications',
                onTap: () => context.go('/notifications'),
                isDark: isDark,
                showChevron: true,
              ),
              _buildDivider(isDark),
              _MenuTile(
                icon: Icons.shield_outlined,
                title: 'Privacy & Security',
                subtitle: 'App security settings',
                onTap: () {},
                isDark: isDark,
                showChevron: true,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
      ],
    );
  }

  Widget _buildAppSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('APP', isDark),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.palette_outlined,
                title: 'Appearance',
                subtitle: 'Theme mode',
                onTap: () {},
                isDark: isDark,
                showChevron: false,
                trailing: _ThemeToggle(isDark: isDark),
              ),
              _buildDivider(isDark),
              _MenuTile(
                icon: Icons.translate_rounded,
                title: 'Language',
                subtitle: 'English',
                onTap: () => context.go('/language'),
                isDark: isDark,
                showChevron: true,
              ),
              _buildDivider(isDark),
              _MenuTile(
                icon: Icons.storage_rounded,
                title: 'VPN Profiles',
                subtitle: 'Manage your profiles',
                onTap: () {},
                isDark: isDark,
                showChevron: true,
              ),
              _buildDivider(isDark),
              _MenuTile(
                icon: Icons.system_update_outlined,
                title: 'Updates',
                subtitle: 'Version 1.0.0',
                onTap: () => context.go('/update'),
                isDark: isDark,
                showChevron: true,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
      ],
    );
  }

  Widget _buildSupportSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('SUPPORT', isDark),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              _MenuTile(
                icon: Icons.help_outline_rounded,
                title: 'Help Center',
                subtitle: 'FAQs and guides',
                onTap: () => context.go('/support'),
                isDark: isDark,
                showChevron: true,
              ),
              _buildDivider(isDark),
              _MenuTile(
                icon: Icons.info_outline_rounded,
                title: 'About App',
                subtitle: 'Version 1.0.0',
                onTap: () => context.go('/about'),
                isDark: isDark,
                showChevron: true,
              ),
              _buildDivider(isDark),
              _MenuTile(
                icon: Icons.rate_review_outlined,
                title: 'Rate Us',
                subtitle: 'Share your experience',
                onTap: () {},
                isDark: isDark,
                showChevron: true,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0),
      ],
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      indent: 56,
      color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref, bool isDark) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () async {
          await ref.read(authNotifierProvider.notifier).logout();
          if (context.mounted) {
            context.go('/login');
          }
        },
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: AppTheme.error.withOpacity(0.5)),
          foregroundColor: AppTheme.error,
        ),
        child: const Padding(
          padding: EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded),
              SizedBox(width: 8),
              Text(
                'Log Out',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDark;
  final bool showChevron;
  final Widget? trailing;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.isDark,
    this.showChevron = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.primaryLight.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppTheme.primaryLight, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : AppTheme.textPrimaryLight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
        ),
      ),
      trailing: trailing ??
          (showChevron
              ? Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
                  size: 20,
                )
              : null),
      onTap: onTap,
    );
  }
}

class _ThemeToggle extends ConsumerWidget {
  final bool isDark;

  const _ThemeToggle({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          themeMode == ThemeMode.light
              ? 'Light'
              : themeMode == ThemeMode.dark
                  ? 'Dark'
                  : 'System',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 50,
          height: 28,
          decoration: BoxDecoration(
            color: themeMode == ThemeMode.dark
                ? AppTheme.primaryLight
                : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  Icons.light_mode_rounded,
                  size: 16,
                  color: themeMode == ThemeMode.light
                      ? Colors.white
                      : (isDark ? Colors.white38 : Colors.black26),
                ),
                Icon(
                  Icons.dark_mode_rounded,
                  size: 16,
                  color: themeMode == ThemeMode.dark
                      ? Colors.white
                      : (isDark ? Colors.white38 : Colors.black26),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
