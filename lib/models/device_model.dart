import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityStatus { walking, idle, possibleFall, unknown }
enum ConnectionStatus { connected, disconnected }
enum AlertType { fallDetected, panicPressed, unusualInactivity, lowBattery, unknown }
enum AlertSeverity { critical, high, medium, low }

// ─────────────────────────────────────────────
// Device Model
// ─────────────────────────────────────────────
class DeviceModel {
  final String deviceId;
  final String deviceName;
  final double batteryLevel;
  final ConnectionStatus connectionStatus;
  final ActivityStatus activityStatus;
  final GeoPoint? location;
  final double? locationAccuracy;
  final double? speed;
  final DateTime lastUpdated;
  final String? pairedCaregiverId;

  const DeviceModel({
    required this.deviceId,
    required this.deviceName,
    required this.batteryLevel,
    required this.connectionStatus,
    required this.activityStatus,
    this.location,
    this.locationAccuracy,
    this.speed,
    required this.lastUpdated,
    this.pairedCaregiverId,
  });

  factory DeviceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DeviceModel(
      deviceId: doc.id,
      deviceName: data['deviceName'] ?? 'SmartStick',
      batteryLevel: (data['batteryLevel'] ?? 0).toDouble(),
      connectionStatus: data['connectionStatus'] == 'connected'
          ? ConnectionStatus.connected
          : ConnectionStatus.disconnected,
      activityStatus: _parseActivity(data['activityStatus']),
      location: data['location'] as GeoPoint?,
      locationAccuracy: (data['locationAccuracy'] as num?)?.toDouble(),
      speed: (data['speed'] as num?)?.toDouble(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pairedCaregiverId: data['pairedCaregiverId'],
    );
  }

  Map<String, dynamic> toFirestore() => {
        'deviceName': deviceName,
        'batteryLevel': batteryLevel,
        'connectionStatus': connectionStatus == ConnectionStatus.connected ? 'connected' : 'disconnected',
        'activityStatus': activityStatus.name,
        'location': location,
        'locationAccuracy': locationAccuracy,
        'speed': speed,
        'lastUpdated': Timestamp.fromDate(lastUpdated),
        'pairedCaregiverId': pairedCaregiverId,
      };

  static ActivityStatus _parseActivity(String? value) {
    switch (value) {
      case 'walking': return ActivityStatus.walking;
      case 'idle': return ActivityStatus.idle;
      case 'possibleFall': return ActivityStatus.possibleFall;
      default: return ActivityStatus.unknown;
    }
  }

  String get activityLabel {
    switch (activityStatus) {
      case ActivityStatus.walking: return 'Walking';
      case ActivityStatus.idle: return 'Idle';
      case ActivityStatus.possibleFall: return 'Possible Fall';
      case ActivityStatus.unknown: return 'Unknown';
    }
  }

  String get connectionLabel =>
      connectionStatus == ConnectionStatus.connected ? 'Connected' : 'Disconnected';

  DeviceModel copyWith({
    double? batteryLevel,
    ConnectionStatus? connectionStatus,
    ActivityStatus? activityStatus,
    GeoPoint? location,
    double? locationAccuracy,
    double? speed,
    DateTime? lastUpdated,
  }) =>
      DeviceModel(
        deviceId: deviceId,
        deviceName: deviceName,
        batteryLevel: batteryLevel ?? this.batteryLevel,
        connectionStatus: connectionStatus ?? this.connectionStatus,
        activityStatus: activityStatus ?? this.activityStatus,
        location: location ?? this.location,
        locationAccuracy: locationAccuracy ?? this.locationAccuracy,
        speed: speed ?? this.speed,
        lastUpdated: lastUpdated ?? this.lastUpdated,
        pairedCaregiverId: pairedCaregiverId,
      );
}

// ─────────────────────────────────────────────
// Alert Model
// ─────────────────────────────────────────────
class AlertModel {
  final String alertId;
  final String deviceId;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String description;
  final GeoPoint? location;
  final DateTime timestamp;
  final bool isRead;
  final bool isDismissed;

  const AlertModel({
    required this.alertId,
    required this.deviceId,
    required this.type,
    required this.severity,
    required this.title,
    required this.description,
    this.location,
    required this.timestamp,
    this.isRead = false,
    this.isDismissed = false,
  });

  factory AlertModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlertModel(
      alertId: doc.id,
      deviceId: data['deviceId'] ?? '',
      type: _parseAlertType(data['type']),
      severity: _parseSeverity(data['severity']),
      title: data['title'] ?? 'Alert',
      description: data['description'] ?? '',
      location: data['location'] as GeoPoint?,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
      isDismissed: data['isDismissed'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'deviceId': deviceId,
        'type': type.name,
        'severity': severity.name,
        'title': title,
        'description': description,
        'location': location,
        'timestamp': Timestamp.fromDate(timestamp),
        'isRead': isRead,
        'isDismissed': isDismissed,
      };

  static AlertType _parseAlertType(String? value) {
    switch (value) {
      case 'fallDetected': return AlertType.fallDetected;
      case 'panicPressed': return AlertType.panicPressed;
      case 'unusualInactivity': return AlertType.unusualInactivity;
      case 'lowBattery': return AlertType.lowBattery;
      default: return AlertType.unknown;
    }
  }

  static AlertSeverity _parseSeverity(String? value) {
    switch (value) {
      case 'critical': return AlertSeverity.critical;
      case 'high': return AlertSeverity.high;
      case 'medium': return AlertSeverity.medium;
      case 'low': return AlertSeverity.low;
      default: return AlertSeverity.low;
    }
  }

  AlertModel copyWith({bool? isRead, bool? isDismissed}) => AlertModel(
        alertId: alertId,
        deviceId: deviceId,
        type: type,
        severity: severity,
        title: title,
        description: description,
        location: location,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
        isDismissed: isDismissed ?? this.isDismissed,
      );
}

// ─────────────────────────────────────────────
// Caregiver Model
// ─────────────────────────────────────────────
class CaregiverModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? pairedDeviceId;
  final String? phoneNumber;
  final DateTime createdAt;

  const CaregiverModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.pairedDeviceId,
    this.phoneNumber,
    required this.createdAt,
  });

  factory CaregiverModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CaregiverModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? 'Caregiver',
      photoUrl: data['photoUrl'],
      pairedDeviceId: data['pairedDeviceId'],
      phoneNumber: data['phoneNumber'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'email': email,
        'displayName': displayName,
        'photoUrl': photoUrl,
        'pairedDeviceId': pairedDeviceId,
        'phoneNumber': phoneNumber,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  bool get hasPairedDevice => pairedDeviceId != null && pairedDeviceId!.isNotEmpty;

  CaregiverModel copyWith({
    String? displayName,
    String? photoUrl,
    String? pairedDeviceId,
    String? phoneNumber,
  }) =>
      CaregiverModel(
        uid: uid,
        email: email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        pairedDeviceId: pairedDeviceId ?? this.pairedDeviceId,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        createdAt: createdAt,
      );
}
