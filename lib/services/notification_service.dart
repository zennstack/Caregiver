import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vibration/vibration.dart';
import 'package:flutter/foundation.dart';

// Background handler - must be top-level
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.instance._showNotification(message);
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Channel IDs
  static const String _emergencyChannelId = 'smartstick_emergency';
  static const String _generalChannelId = 'smartstick_general';

  Future<void> initialize() async {
    // Request permissions
    await _fcm.requestPermission(
      alert: true, badge: true, sound: true, criticalAlert: true,
    );

    // Local notifications setup
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    // Create notification channels
    await _createChannels();

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Background handler - not supported on Web
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }
  }

  Future<void> _createChannels() async {
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _emergencyChannelId,
        'Emergency Alerts',
        description: 'Critical emergency alerts from SmartStick',
        importance: Importance.max,
        sound: RawResourceAndroidNotificationSound('emergency_alert'),
        enableVibration: true,
        playSound: true,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _generalChannelId,
        'General Notifications',
        description: 'General SmartStick notifications',
        importance: Importance.defaultImportance,
      ),
    );
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final isEmergency = message.data['type'] == 'fallDetected' ||
        message.data['type'] == 'panicPressed';

    if (isEmergency) {
      _triggerEmergencyAlert();
    }

    _showNotification(message);
  }

  Future<void> _showNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final isEmergency = message.data['type'] == 'fallDetected' ||
        message.data['type'] == 'panicPressed';

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          isEmergency ? _emergencyChannelId : _generalChannelId,
          isEmergency ? 'Emergency Alerts' : 'General Notifications',
          importance: isEmergency ? Importance.max : Importance.defaultImportance,
          priority: isEmergency ? Priority.max : Priority.defaultPriority,
          fullScreenIntent: isEmergency,
          category: isEmergency ? AndroidNotificationCategory.alarm : null,
          color: isEmergency
              ? const Color(0xFFD32F2F)
              : const Color(0xFF2979FF),
        ),
      ),
    );
  }

  Future<void> _triggerEmergencyAlert() async {
    if (kIsWeb) return; // Vibration not reliably supported on all browsers
    if (await Vibration.hasVibrator() ?? false) {
      // Long vibration pattern for emergency
      await Vibration.vibrate(
        pattern: [0, 500, 200, 500, 200, 1000],
        repeat: 2,
      );
    }
  }

  Future<String?> getToken() => _fcm.getToken();

  Stream<String> get tokenRefreshStream => _fcm.onTokenRefresh;
}
