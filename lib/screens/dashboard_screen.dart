import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/status_card.dart';
import '../widgets/sos_button.dart';
import '../models/device_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final device = provider.device;
    final caregiver = provider.caregiver;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, caregiver?.displayName ?? 'Caregiver', provider.unreadAlertsCount),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(delegate: SliverChildListDelegate([
              // ── Device Banner ──────────────────────────────
              _DeviceBanner(device: device),
              const SizedBox(height: 20),

              // ── Status Grid ────────────────────────────────
              if (device != null) ...[
                _buildStatusGrid(device),
                const SizedBox(height: 32),
              ] else
                _buildNoDevice(),

              // ── SOS Section ────────────────────────────────
              const Text('Emergency', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                  color: AppColors.textMuted, letterSpacing: 1)),
              const SizedBox(height: 16),
              Center(child: Column(children: [
                SOSButton(onPressed: () => _confirmSOS(context, provider)),
                const SizedBox(height: 12),
                Text(
                  device != null ? "${device.deviceName} · Tap to send SOS" : 'No device paired',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ])),
              const SizedBox(height: 32),
            ])),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext ctx, String name, int unread) =>
      SliverAppBar(
        floating: true,
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Dashboard', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          Text('Good ${_greeting()}, $name', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
        actions: [
          if (unread > 0)
            Stack(children: [
              IconButton(icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary), onPressed: () {}),
              Positioned(top: 8, right: 8, child: Container(
                width: 16, height: 16,
                decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                child: Center(child: Text('$unread', style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w800))))),
            ])
          else
            IconButton(icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      );

  Widget _buildStatusGrid(DeviceModel device) {
    final activityColor = _activityColor(device.activityStatus);
    final connColor = device.connectionStatus == ConnectionStatus.connected
        ? AppColors.connected : AppColors.disconnected;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Status Overview', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
          color: AppColors.textMuted, letterSpacing: 1)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: BatteryCard(batteryLevel: device.batteryLevel)),
        const SizedBox(width: 12),
        Expanded(child: StatusCard(
          label: 'ACTIVITY',
          value: device.activityLabel,
          icon: _activityIcon(device.activityStatus),
          iconColor: activityColor,
        )),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: StatusCard(
          label: 'CONNECTION',
          value: device.connectionLabel,
          icon: device.connectionStatus == ConnectionStatus.connected
              ? Icons.wifi : Icons.wifi_off,
          iconColor: connColor,
        )),
        const SizedBox(width: 12),
        Expanded(child: StatusCard(
          label: 'LAST UPDATE',
          value: _timeAgo(device.lastUpdated),
          icon: Icons.access_time,
          iconColor: AppColors.primaryLight,
        )),
      ]),
    ]);
  }

  Widget _buildNoDevice() => Container(
    margin: const EdgeInsets.only(bottom: 32),
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.cardBorder)),
    child: const Column(children: [
      Icon(Icons.link_off, size: 48, color: AppColors.textMuted),
      SizedBox(height: 12),
      Text('No device data', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
      SizedBox(height: 4),
      Text('Waiting for SmartStick to connect...', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
    ]));

  void _confirmSOS(BuildContext context, AppProvider provider) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Send SOS Alert?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
      content: const Text('This will create an emergency alert for the SmartStick user.',
          style: TextStyle(color: AppColors.textSecondary)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10)),
          onPressed: () { Navigator.pop(ctx); provider.triggerSOS(); },
          child: const Text('Send SOS')),
      ],
    ));
  }

  Color _activityColor(ActivityStatus s) {
    switch (s) {
      case ActivityStatus.walking: return AppColors.walking;
      case ActivityStatus.idle: return AppColors.idle;
      case ActivityStatus.possibleFall: return AppColors.fall;
      case ActivityStatus.unknown: return AppColors.textMuted;
    }
  }

  IconData _activityIcon(ActivityStatus s) {
    switch (s) {
      case ActivityStatus.walking: return Icons.directions_walk;
      case ActivityStatus.idle: return Icons.person;
      case ActivityStatus.possibleFall: return Icons.warning_amber_rounded;
      case ActivityStatus.unknown: return Icons.help_outline;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

class _DeviceBanner extends StatelessWidget {
  final DeviceModel? device;
  const _DeviceBanner({this.device});

  @override
  Widget build(BuildContext context) {
    final isConnected = device?.connectionStatus == ConnectionStatus.connected;
    final color = isConnected ? AppColors.connected : AppColors.disconnected;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))]),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.accessibility_new, color: AppColors.primary, size: 24)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(device?.deviceName ?? 'SmartStick',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(device?.deviceId ?? 'Not paired',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.3))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 5),
            Text(isConnected ? 'Connected' : 'Offline',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
          ])),
      ]));
  }
}
