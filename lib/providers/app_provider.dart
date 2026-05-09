import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/device_model.dart';
import '../services/auth_service.dart';
import '../services/device_service.dart';

class AppProvider extends ChangeNotifier {
  final AuthService _authService;
  final DeviceService _deviceService;

  AppProvider({
    required AuthService authService,
    required DeviceService deviceService,
  })  : _authService = authService,
        _deviceService = deviceService {
    _init();
  }

  // ── State ────────────────────────────────────────────────────
  User? _user;
  CaregiverModel? _caregiver;
  DeviceModel? _device;
  List<AlertModel> _alerts = [];
  AlertModel? _activeEmergencyAlert;

  bool _isLoading = false;
  String? _error;

  // ── Getters ──────────────────────────────────────────────────
  User? get user => _user;
  CaregiverModel? get caregiver => _caregiver;
  DeviceModel? get device => _device;
  List<AlertModel> get alerts => _alerts;
  AlertModel? get activeEmergencyAlert => _activeEmergencyAlert;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSignedIn => _user != null;
  bool get hasPairedDevice => _caregiver?.hasPairedDevice ?? false;
  int get unreadAlertsCount => _alerts.where((a) => !a.isRead).length;

  // ── Subscriptions ────────────────────────────────────────────
  Stream<DeviceModel?>? _deviceStream;
  Stream<List<AlertModel>>? _alertsStream;

  // ── Init ─────────────────────────────────────────────────────
  void _init() {
    _authService.authStateChanges.listen((user) async {
      _user = user;
      if (user != null) {
        await _loadCaregiverProfile();
      } else {
        _caregiver = null;
        _device = null;
        _alerts = [];
      }
      notifyListeners();
    });
  }

  Future<void> _loadCaregiverProfile() async {
    _authService.caregiverProfileStream().listen((caregiver) {
      _caregiver = caregiver;
      if (caregiver?.pairedDeviceId != null) {
        _subscribeToDevice(caregiver!.pairedDeviceId!);
      }
      notifyListeners();
    });
  }

  void _subscribeToDevice(String deviceId) {
    _deviceStream = _deviceService.deviceStream(deviceId);
    _deviceStream!.listen((device) {
      _device = device;
      notifyListeners();
    });

    _alertsStream = _deviceService.alertsStream(deviceId);
    _alertsStream!.listen((alerts) {
      _alerts = alerts;
      // Check for new critical alerts
      final critical = alerts.where(
        (a) => a.severity == AlertSeverity.critical && !a.isRead,
      ).toList();
      if (critical.isNotEmpty) {
        _activeEmergencyAlert = critical.first;
      }
      notifyListeners();
    });
  }

  // ── Auth Actions ─────────────────────────────────────────────
  Future<String?> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.signIn(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> signUp(String email, String password, String name) async {
    _setLoading(true);
    try {
      await _authService.signUp(email: email, password: password, displayName: name);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() => _authService.signOut();

  Future<String?> resetPassword(String email) async {
    try {
      await _authService.sendPasswordReset(email);
      return null;
    } on FirebaseAuthException catch (e) {
      return AuthService.friendlyError(e);
    }
  }

  // ── Device Actions ───────────────────────────────────────────
  Future<PairingResult> pairDevice(String deviceId) async {
    _setLoading(true);
    try {
      final result = await _deviceService.pairDevice(deviceId);
      return result;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> unpairDevice() async {
    if (_caregiver?.pairedDeviceId == null) return;
    await _deviceService.unpairDevice(_caregiver!.pairedDeviceId!);
  }

  Future<void> triggerSOS() async {
    if (_caregiver?.pairedDeviceId == null) return;
    await _deviceService.createSosAlert(_caregiver!.pairedDeviceId!);
  }

  // ── Alert Actions ────────────────────────────────────────────
  Future<void> markAlertRead(String alertId) =>
      _deviceService.markAlertRead(alertId);

  Future<void> dismissAlert(String alertId) async {
    await _deviceService.dismissAlert(alertId);
    if (_activeEmergencyAlert?.alertId == alertId) {
      _activeEmergencyAlert = null;
      notifyListeners();
    }
  }

  void clearActiveEmergency() {
    _activeEmergencyAlert = null;
    notifyListeners();
  }

  // ── Helpers ──────────────────────────────────────────────────
  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}
