import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/device_model.dart';

class DeviceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  // ── Device Stream ───────────────────────────────────────────
  Stream<DeviceModel?> deviceStream(String deviceId) => _db
      .collection('devices')
      .doc(deviceId)
      .snapshots()
      .map((doc) => doc.exists ? DeviceModel.fromFirestore(doc) : null);

  // ── Pair Device ─────────────────────────────────────────────
  /// Verifies the device exists and is not already paired,
  /// then links it to this caregiver's account.
  Future<PairingResult> pairDevice(String deviceId) async {
    final deviceRef = _db.collection('devices').doc(deviceId.toUpperCase());
    final deviceDoc = await deviceRef.get();

    if (!deviceDoc.exists) {
      return PairingResult.notFound;
    }

    final data = deviceDoc.data()!;
    final existingCaregiver = data['pairedCaregiverId'] as String?;

    if (existingCaregiver != null &&
        existingCaregiver.isNotEmpty &&
        existingCaregiver != _uid) {
      return PairingResult.alreadyPaired;
    }

    // Link device → caregiver
    await deviceRef.update({'pairedCaregiverId': _uid});

    // Link caregiver → device
    await _db
        .collection('users')
        .doc(_uid)
        .update({'pairedDeviceId': deviceId.toUpperCase()});

    return PairingResult.success;
  }

  // ── Unpair Device ───────────────────────────────────────────
  Future<void> unpairDevice(String deviceId) async {
    await _db
        .collection('devices')
        .doc(deviceId)
        .update({'pairedCaregiverId': FieldValue.delete()});
    await _db
        .collection('users')
        .doc(_uid)
        .update({'pairedDeviceId': FieldValue.delete()});
  }

  // ── Alerts Stream ───────────────────────────────────────────
  Stream<List<AlertModel>> alertsStream(String deviceId) => _db
      .collection('alerts')
      .where('deviceId', isEqualTo: deviceId)
      .where('isDismissed', isEqualTo: false)
      .orderBy('timestamp', descending: true)
      .limit(50)
      .snapshots()
      .map((snap) => snap.docs.map(AlertModel.fromFirestore).toList());

  // ── Mark Alert Read ─────────────────────────────────────────
  Future<void> markAlertRead(String alertId) =>
      _db.collection('alerts').doc(alertId).update({'isRead': true});

  // ── Dismiss Alert ───────────────────────────────────────────
  Future<void> dismissAlert(String alertId) =>
      _db.collection('alerts').doc(alertId).update({'isDismissed': true});

  // ── Create SOS Alert (from caregiver side) ──────────────────
  Future<void> createSosAlert(String deviceId) async {
    await _db.collection('alerts').add({
      'deviceId': deviceId,
      'type': 'panicPressed',
      'severity': 'critical',
      'title': 'SOS Triggered by Caregiver',
      'description': 'Caregiver manually triggered SOS',
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
      'isDismissed': false,
    });
  }

  // ── Validate Device ID format ───────────────────────────────
  static bool isValidDeviceId(String id) =>
      RegExp(r'^SS-[A-Z0-9]{6}$').hasMatch(id.toUpperCase());
}

enum PairingResult { success, notFound, alreadyPaired, error }
