import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../models/device_model.dart';
import 'dashboard_screen.dart';
import 'map_screen.dart';
import 'alerts_screen.dart';
import 'settings_screen.dart';
import 'emergency_alert_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    MapScreen(),
    AlertsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    // Show emergency alert overlay when a critical alert comes in
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final emergency = provider.activeEmergencyAlert;
      if (emergency != null) {
        _showEmergencyOverlay(emergency);
        provider.clearActiveEmergency();
      }
    });

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        unreadCount: provider.unreadAlertsCount,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }

  void _showEmergencyOverlay(AlertModel alert) {
    Navigator.of(context).push(PageRouteBuilder(
      opaque: false,
      pageBuilder: (_, __, ___) => EmergencyAlertScreen(alert: alert),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    ));
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final int unreadCount;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.currentIndex,
    required this.unreadCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard,
                label: 'Dashboard', index: 0, currentIndex: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.map_outlined, activeIcon: Icons.map,
                label: 'Map', index: 1, currentIndex: currentIndex, onTap: onTap),
            _NavItemBadged(icon: Icons.notifications_outlined, activeIcon: Icons.notifications,
                label: 'Alerts', index: 2, currentIndex: currentIndex,
                onTap: onTap, badgeCount: unreadCount),
            _NavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings,
                label: 'Settings', index: 3, currentIndex: currentIndex, onTap: onTap),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final int index, currentIndex;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon, required this.activeIcon, required this.label,
    required this.index, required this.currentIndex, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == currentIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary.withValues(alpha: 0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(isActive ? activeIcon : icon,
                color: isActive ? AppColors.primary : AppColors.textMuted, size: 22)),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
              color: isActive ? AppColors.primary : AppColors.textMuted)),
        ])),
    );
  }
}

class _NavItemBadged extends _NavItem {
  final int badgeCount;

  const _NavItemBadged({
    required super.icon, required super.activeIcon, required super.label,
    required super.index, required super.currentIndex, required super.onTap,
    required this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(clipBehavior: Clip.none, children: [
      super.build(context),
      if (badgeCount > 0)
        Positioned(top: 4, right: 4,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
            child: Text('$badgeCount',
                style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w800)))),
    ]);
  }
}
