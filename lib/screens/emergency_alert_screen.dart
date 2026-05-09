import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import '../providers/app_provider.dart';
import '../models/device_model.dart';
import '../theme/app_theme.dart';

class EmergencyAlertScreen extends StatefulWidget {
  final AlertModel alert;
  const EmergencyAlertScreen({super.key, required this.alert});

  @override
  State<EmergencyAlertScreen> createState() => _EmergencyAlertScreenState();
}

class _EmergencyAlertScreenState extends State<EmergencyAlertScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Vibrate on show
    _vibrate();
  }

  Future<void> _vibrate() async {
    if (await Vibration.hasVibrator() ?? false) {
      await Vibration.vibrate(pattern: [0, 600, 200, 600, 200, 1200], repeat: 3);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    Vibration.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isfall = widget.alert.type == AlertType.fallDetected;
    return Scaffold(
      backgroundColor: AppColors.error,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(),

            // ── Pulsing Icon ───────────────────────────────
            AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, child) => Transform.scale(scale: _pulseAnim.value, child: child),
              child: Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.15),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 3)),
                child: Icon(
                  isfall ? Icons.person_off : Icons.warning_amber_rounded,
                  size: 60, color: Colors.white)),
            ),
            const SizedBox(height: 32),

            const Text('EMERGENCY ALERT',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800,
                    color: Colors.white70, letterSpacing: 3)),
            const SizedBox(height: 12),
            Text(widget.alert.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900,
                    color: Colors.white, height: 1.1)),
            const SizedBox(height: 16),
            Text(widget.alert.description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white70)),
            const SizedBox(height: 24),

            // Location
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.location_on, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  widget.alert.location != null
                      ? '${widget.alert.location!.latitude.toStringAsFixed(4)}° N, ${widget.alert.location!.longitude.toStringAsFixed(4)}° E'
                      : 'Location unavailable',
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
              ])),
            const SizedBox(height: 8),
            Text(_timeLabel(widget.alert.timestamp),
                style: const TextStyle(color: Colors.white60, fontSize: 13)),

            const Spacer(),

            // ── Action Buttons ─────────────────────────────
            SizedBox(width: double.infinity, height: 56,
              child: ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                icon: const Icon(Icons.phone, size: 20),
                label: const Text('CALL USER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1)))),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, height: 52,
              child: OutlinedButton.icon(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                icon: const Icon(Icons.directions, size: 18),
                label: const Text('GET DIRECTIONS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5)))),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Vibration.cancel();
                context.read<AppProvider>().dismissAlert(widget.alert.alertId);
                Navigator.of(context).pop();
              },
              child: const Text('Dismiss Alert',
                  style: TextStyle(color: Colors.white60, fontSize: 14, decoration: TextDecoration.underline))),
            const SizedBox(height: 8),
          ]),
        ),
      ),
    );
  }

  String _timeLabel(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now · ${_fmt(dt)}';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago · ${_fmt(dt)}';
    return _fmt(dt);
  }

  String _fmt(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}
