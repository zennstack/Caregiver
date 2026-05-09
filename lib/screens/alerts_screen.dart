import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../models/device_model.dart';
import '../widgets/alert_list_item.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  AlertType? _filter;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final allAlerts = provider.alerts;

    final filtered = _filter == null
        ? allAlerts
        : allAlerts.where((a) => a.type == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Alerts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          if (allAlerts.isNotEmpty)
            Text('${allAlerts.where((a) => !a.isRead).length} unread',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ]),
        backgroundColor: AppColors.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all, color: AppColors.textMuted),
            tooltip: 'Mark all read',
            onPressed: allAlerts.isEmpty ? null : () {
              for (final a in allAlerts) {
                provider.markAlertRead(a.alertId);
              }
            }),
        ],
      ),
      body: Column(children: [
        // ── Filter Chips ──────────────────────────────────
        _FilterRow(
          selected: _filter,
          onChanged: (f) => setState(() => _filter = f),
        ),

        // ── Alert List ────────────────────────────────────
        Expanded(child: filtered.isEmpty
            ? _EmptyState(hasFilter: _filter != null)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (ctx, i) {
                  final alert = filtered[i];
                  return AlertListItem(
                    alert: alert,
                    onTap: () {
                      provider.markAlertRead(alert.alertId);
                      if (alert.severity == AlertSeverity.critical ||
                          alert.severity == AlertSeverity.high) {
                        _showAlertDetail(ctx, alert);
                      }
                    },
                    onDismiss: () => provider.dismissAlert(alert.alertId),
                  );
                },
              )),
      ]),
    );
  }

  void _showAlertDetail(BuildContext context, AlertModel alert) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 36, height: 4,
            decoration: BoxDecoration(color: AppColors.outline, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text(alert.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(alert.description, style: const TextStyle(color: AppColors.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(alert.timestamp.toString(), style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.check),
            label: const Text('Acknowledged'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48))),
        ])));
  }
}

class _FilterRow extends StatelessWidget {
  final AlertType? selected;
  final ValueChanged<AlertType?> onChanged;

  const _FilterRow({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(children: [
        _chip('All', null),
        const SizedBox(width: 8),
        _chip('Fall', AlertType.fallDetected),
        const SizedBox(width: 8),
        _chip('Panic', AlertType.panicPressed),
        const SizedBox(width: 8),
        _chip('Inactivity', AlertType.unusualInactivity),
        const SizedBox(width: 8),
        _chip('Battery', AlertType.lowBattery),
      ]),
    );
  }

  Widget _chip(String label, AlertType? type) {
    final isSelected = selected == type;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onChanged(type),
      backgroundColor: AppColors.surfaceContainerHigh,
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
        fontSize: 13),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.outline),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasFilter;
  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.notifications_none, size: 64, color: AppColors.textMuted),
      const SizedBox(height: 16),
      Text(
        hasFilter ? 'No alerts for this filter' : 'No alerts yet',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      const SizedBox(height: 8),
      const Text('Alerts from your SmartStick will appear here',
          style: TextStyle(color: AppColors.textSecondary)),
    ]));
}
