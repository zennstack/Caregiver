import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'pair_device_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final caregiver = provider.caregiver;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Profile Card ──────────────────────────────────
          _ProfileCard(
            name: caregiver?.displayName ?? 'Caregiver',
            email: caregiver?.email ?? '',
          ),
          const SizedBox(height: 20),

          // ── Device Section ────────────────────────────────
          const _SectionHeader('Device'),
          _SettingsTile(
            icon: Icons.devices_outlined,
            iconColor: AppColors.primary,
            title: 'Paired Device',
            subtitle: caregiver?.pairedDeviceId ?? 'No device paired',
            trailing: TextButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PairDeviceScreen(allowBack: true))),
              child: Text(caregiver?.hasPairedDevice ?? false ? 'Change' : 'Pair Now',
                  style: const TextStyle(color: AppColors.primary))),
          ),
          if (caregiver?.hasPairedDevice ?? false)
            _SettingsTile(
              icon: Icons.link_off,
              iconColor: AppColors.warning,
              title: 'Unpair Device',
              subtitle: 'Remove the SmartStick connection',
              onTap: () => _confirmUnpair(context, provider),
            ),
          const SizedBox(height: 8),

          // ── Notifications ─────────────────────────────────
          const _SectionHeader('Notifications'),
          _SettingsTile(
            icon: Icons.notifications_active_outlined,
            iconColor: AppColors.primaryLight,
            title: 'Emergency Alerts',
            subtitle: 'Full-screen alerts for falls and SOS',
            trailing: Switch(value: true, onChanged: (_) {}, activeThumbColor: AppColors.primary),
          ),
          _SettingsTile(
            icon: Icons.vibration,
            iconColor: AppColors.primaryLight,
            title: 'Vibration',
            subtitle: 'Vibrate on emergency alerts',
            trailing: Switch(value: true, onChanged: (_) {}, activeThumbColor: AppColors.primary),
          ),
          const SizedBox(height: 8),

          // ── About ─────────────────────────────────────────
          const _SectionHeader('About'),
          const _SettingsTile(
            icon: Icons.info_outline,
            iconColor: AppColors.textMuted,
            title: 'App Version',
            subtitle: '1.0.0 · SmartStick Caregiver Companion',
          ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            iconColor: AppColors.textMuted,
            title: 'Privacy Policy',
            onTap: () => launchUrl(Uri.parse('https://smartstick.app/privacy')),
          ),
          const SizedBox(height: 20),

          // ── Sign Out ──────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => _confirmSignOut(context, provider),
              icon: const Icon(Icons.logout, size: 20),
              label: const Text('Sign Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.errorLight,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            )),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _confirmUnpair(BuildContext context, AppProvider provider) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Unpair Device?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      content: const Text('This will disconnect your SmartStick. You can pair again later.',
          style: TextStyle(color: AppColors.textSecondary)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () { Navigator.pop(ctx); provider.unpairDevice(); },
          child: const Text('Unpair', style: TextStyle(color: AppColors.errorLight))),
      ]));
  }

  void _confirmSignOut(BuildContext context, AppProvider provider) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Sign Out?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      content: const Text('You will need to sign in again to monitor your SmartStick.',
          style: TextStyle(color: AppColors.textSecondary)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () { Navigator.pop(ctx); provider.signOut(); },
          child: const Text('Sign Out', style: TextStyle(color: AppColors.errorLight))),
      ]));
  }
}

class _ProfileCard extends StatelessWidget {
  final String name, email;
  const _ProfileCard({required this.name, required this.email});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.cardBorder),
      boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))]),
    child: Row(children: [
      Container(width: 56, height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF2979FF)]),
          borderRadius: BorderRadius.circular(16)),
        child: Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'C',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)))),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(email, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
          child: const Text('Caregiver', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600))),
      ])),
    ]));
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4, left: 4),
    child: Text(title.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
            color: AppColors.textMuted, letterSpacing: 1.2)));
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon, required this.iconColor,
    required this.title, this.subtitle, this.trailing, this.onTap,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.cardBorder)),
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(width: 38, height: 38,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: iconColor, size: 20)),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      subtitle: subtitle != null
          ? Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))
          : null,
      trailing: trailing ?? (onTap != null
          ? const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20) : null),
    ));
}
