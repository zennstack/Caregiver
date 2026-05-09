import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/app_provider.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class PairDeviceScreen extends StatefulWidget {
  final bool allowBack;
  const PairDeviceScreen({super.key, this.allowBack = false});

  @override
  State<PairDeviceScreen> createState() => _PairDeviceScreenState();
}

class _PairDeviceScreenState extends State<PairDeviceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _idController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _cameraActive = false;
  MobileScannerController? _scanCtrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _idController.dispose();
    _scanCtrl?.dispose();
    super.dispose();
  }

  Future<void> _pair(String deviceId) async {
    final id = deviceId.trim().toUpperCase();
    if (!DeviceService.isValidDeviceId(id)) {
      setState(() => _error = 'Invalid ID format. Use SS-XXXXXX');
      return;
    }
    setState(() { _isLoading = true; _error = null; });
    final result = await context.read<AppProvider>().pairDevice(id);
    if (!mounted) return;
    setState(() => _isLoading = false);
    switch (result) {
      case PairingResult.success:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
      case PairingResult.notFound:
        setState(() => _error = 'Device "$id" not found.');
      case PairingResult.alreadyPaired:
        setState(() => _error = 'Device already paired to another caregiver.');
      default:
        setState(() => _error = 'Pairing failed. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pair SmartStick'),
        backgroundColor: AppColors.surface,
        automaticallyImplyLeading: widget.allowBack,
        actions: [
          if (!widget.allowBack)
            TextButton(
              onPressed: () => context.read<AppProvider>().signOut(),
              child: const Text('Sign Out', style: TextStyle(color: AppColors.textMuted)),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner), text: 'Scan QR'),
            Tab(icon: Icon(Icons.keyboard), text: 'Enter ID'),
          ],
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_qrTab(), _manualTab()],
      ),
    );
  }

  Widget _qrTab() => Column(children: [
    Expanded(child: Stack(children: [
      _cameraActive && _scanCtrl != null
          ? MobileScanner(
              controller: _scanCtrl!,
              onDetect: (c) {
                final val = c.barcodes.firstOrNull?.rawValue;
                if (val != null) { _scanCtrl?.stop(); _pair(val); }
              })
          : Container(color: Colors.black,
              child: const Center(child: Icon(Icons.qr_code_scanner, size: 80, color: AppColors.textMuted))),
      Center(child: Container(width: 220, height: 220,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary, width: 2),
            borderRadius: BorderRadius.circular(16)))),
      if (_isLoading) const Center(child: CircularProgressIndicator()),
    ])),
    Padding(padding: const EdgeInsets.all(24), child: Column(children: [
      const Text('Point camera at the QR code on your SmartStick',
          textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
      if (_error != null) ...[const SizedBox(height: 12), _errorBanner()],
      const SizedBox(height: 16),
      OutlinedButton.icon(
        onPressed: () => setState(() {
          _cameraActive = !_cameraActive;
          if (_cameraActive) {
            _scanCtrl = MobileScannerController();
          
          } else { _scanCtrl?.dispose(); _scanCtrl = null; }
        }),
        icon: Icon(_cameraActive ? Icons.stop : Icons.camera_alt),
        label: Text(_cameraActive ? 'Stop Camera' : 'Start Camera')),
    ])),
  ]);

  Widget _manualTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 24),
      Center(child: Container(width: 100, height: 100,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3))),
          child: const Icon(Icons.accessibility_new, size: 52, color: AppColors.primary))),
      const SizedBox(height: 24),
      const Text('Enter Device ID', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      const SizedBox(height: 8),
      const Text('Find the unique ID printed on your SmartStick device.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
      const SizedBox(height: 28),
      TextFormField(
        controller: _idController,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600, letterSpacing: 2),
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [_UpperCaseFormatter(), LengthLimitingTextInputFormatter(9)],
        decoration: const InputDecoration(
          labelText: 'Device ID', hintText: 'SS-A1B2C3',
          prefixIcon: Icon(Icons.devices, color: AppColors.primary))),
      const SizedBox(height: 6),
      const Text('Format: SS-XXXXXX', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
      if (_error != null) ...[const SizedBox(height: 16), _errorBanner()],
      const SizedBox(height: 32),
      SizedBox(width: double.infinity, height: 56,
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : () => _pair(_idController.text),
          icon: _isLoading
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.link),
          label: Text(_isLoading ? 'Pairing...' : 'Pair Device'))),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.15))),
        child: const Row(children: [
          Icon(Icons.security, color: AppColors.primary, size: 18),
          SizedBox(width: 10),
          Expanded(child: Text('Once paired, only your account can monitor this device.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary))),
        ])),
    ]),
  );

  Widget _errorBanner() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.error.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.error.withValues(alpha: 0.3))),
    child: Row(children: [
      const Icon(Icons.error_outline, color: AppColors.errorLight, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.errorLight, fontSize: 13))),
    ]));
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue nw) =>
      nw.copyWith(text: nw.text.toUpperCase());
}
