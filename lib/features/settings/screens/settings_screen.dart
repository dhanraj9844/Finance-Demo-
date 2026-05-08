import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';
import '../../../app/theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Appearance section ─────────────────
          _SectionLabel(label: 'Appearance'),
          const SizedBox(height: 12),

          // Dark mode toggle
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            iconColor: const Color(0xFF534AB7),
            title: 'Dark mode',
            subtitle: isDark ? 'On' : 'Off',
            trailing: Switch(
              value: isDark,
              onChanged: (_) {
                ref.read(themeProvider.notifier).toggleTheme();
              },
              activeColor: AppColors.primary,
            ),
          ),

          // Theme options
          _SettingsTile(
            icon: Icons.phone_android_outlined,
            iconColor: AppColors.secondary,
            title: 'Follow system theme',
            subtitle: 'Use device light/dark setting',
            trailing: Radio<ThemeMode>(
              value: ThemeMode.system,
              groupValue: themeMode,
              onChanged: (v) => ref.read(themeProvider.notifier).setTheme(v!),
              activeColor: AppColors.primary,
            ),
          ),

          const SizedBox(height: 24),

          // ── Account section ────────────────────
          _SectionLabel(label: 'Account'),
          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.person_outline,
            iconColor: AppColors.primary,
            title: 'Edit profile',
            subtitle: 'Name, avatar, currency',
            onTap: () {},
          ),

          _SettingsTile(
            icon: Icons.notifications_outlined,
            iconColor: const Color(0xFFBA7517),
            title: 'Notifications',
            subtitle: 'Manage alerts and reminders',
            onTap: () {},
          ),

          _SettingsTile(
            icon: Icons.security_outlined,
            iconColor: AppColors.savings,
            title: 'Security',
            subtitle: 'Biometric lock, PIN',
            onTap: () {},
          ),

          const SizedBox(height: 24),

          // ── Data section ───────────────────────
          _SectionLabel(label: 'Data'),
          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.download_outlined,
            iconColor: AppColors.income,
            title: 'Export data',
            subtitle: 'Download as CSV or PDF',
            onTap: () {},
          ),

          _SettingsTile(
            icon: Icons.delete_outline,
            iconColor: AppColors.expense,
            title: 'Clear all data',
            subtitle: 'Delete all transactions and goals',
            onTap: () => _confirmClear(context),
          ),

          const SizedBox(height: 24),

          // ── About section ──────────────────────
          _SectionLabel(label: 'About'),
          const SizedBox(height: 12),

          _SettingsTile(
            icon: Icons.star_outline,
            iconColor: const Color(0xFFBA7517),
            title: 'Rate the app',
            subtitle: 'Love the app? Rate us 5 stars',
            onTap: () {},
          ),

          _SettingsTile(
            icon: Icons.share_outlined,
            iconColor: AppColors.secondary,
            title: 'Share app',
            subtitle: 'Tell your friends about it',
            onTap: () {},
          ),

          _SettingsTile(
            icon: Icons.info_outline,
            iconColor: AppColors.textSecondary,
            title: 'App version',
            subtitle: 'v1.0.0',
            onTap: () {},
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Clear all data?'),
        content: const Text(
          'This will permanently delete all your transactions and goals.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Clear',
              style: TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );
  }
}

// Section label widget
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 0.8,
      ),
    );
  }
}

// Individual settings tile
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Detect current theme
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing:
            trailing ??
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textSecondary,
            ),
      ),
    );
  }
}
