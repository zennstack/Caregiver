import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../models/device_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  static const _defaultLatLng = LatLng(14.5995, 120.9842); // Manila

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  LatLng? _deviceLatLng(GeoPoint? gp) =>
      gp != null ? LatLng(gp.latitude, gp.longitude) : null;

  void _centerToUser(LatLng pos) {
    _mapController.move(pos, 16.0);
  }

  @override
  Widget build(BuildContext context) {
    final device = context.watch<AppProvider>().device;
    final location = _deviceLatLng(device?.location);
    final center = location ?? _defaultLatLng;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        // ── Map ───────────────────────────────────────────
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 15.0,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            // Dark Matter Tile Layer
            TileLayer(
              urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.example.smartstick_caregiver',
            ),
            // User Marker Layer
            if (location != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: location,
                    width: 60,
                    height: 60,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Text(
                            device?.deviceName ?? 'User',
                            style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Icon(Icons.location_on, color: AppColors.primary, size: 36),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),

        // ── Top Bar ───────────────────────────────────────
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          child: Row(children: [
            Expanded(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Live Location', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                Text(
                  location != null ? 'Updated just now' : 'Waiting for location...',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ]))),
            const SizedBox(width: 10),
            // Speed / accuracy pill
            if (device?.speed != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder)),
                child: Column(children: [
                  Text(_speedText(device?.speed),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  const Text('km/h', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                ])),
          ]),
        ),

        // ── Center Button ─────────────────────────────────
        if (location != null)
          Positioned(
            right: 16,
            bottom: 240,
            child: FloatingActionButton.small(
              heroTag: 'center_btn',
              backgroundColor: AppColors.surface,
              onPressed: () => _centerToUser(location),
              child: const Icon(Icons.my_location, color: AppColors.primary))),

        // ── Bottom Sheet ──────────────────────────────────
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: _BottomLocationSheet(device: device, location: location)),
      ]),
    );
  }

  String _speedText(double? speed) =>
      speed != null ? speed.toStringAsFixed(1) : '0.0';
}

class _BottomLocationSheet extends StatelessWidget {
  final DeviceModel? device;
  final LatLng? location;

  const _BottomLocationSheet({this.device, this.location});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: AppColors.cardBorder)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 36, height: 4,
            decoration: BoxDecoration(color: AppColors.outline, borderRadius: BorderRadius.circular(2)))),
        const SizedBox(height: 16),
        Row(children: [
          const Icon(Icons.location_on, color: AppColors.primary, size: 20),
          const SizedBox(width: 8),
          Text(device?.deviceName ?? 'SmartStick',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ]),
        const SizedBox(height: 8),
        if (location != null) ...[
          Text(
            '${location!.latitude.toStringAsFixed(4)}° N, ${location!.longitude.toStringAsFixed(4)}° E',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontFamily: 'monospace')),
          const SizedBox(height: 16),
        ] else
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text('Location unavailable', style: TextStyle(color: AppColors.textMuted))),

        Row(children: [
          Expanded(child: ElevatedButton.icon(
            onPressed: location != null ? () {} : null,
            icon: const Icon(Icons.directions, size: 18),
            label: const Text('Get Directions'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 16)))),
          const SizedBox(width: 12),
          Expanded(child: OutlinedButton.icon(
            onPressed: location != null ? () {} : null,
            icon: const Icon(Icons.my_location, size: 18),
            label: const Text('Center'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 16)))),
        ]),
      ]),
    );
  }
}
