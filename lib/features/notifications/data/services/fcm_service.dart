// import 'package:firebase_messaging/firebase_messaging.dart' as firebase_messaging;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../models/notification_type.dart';
import 'local_notification_service.dart';

class FCMService {
  static final FCMService _instance = FCMService._internal();
  factory FCMService() => _instance;
  FCMService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final LocalNotificationService _localNotifications =
      LocalNotificationService();
  bool _initialized = false;

  // Initialize FCM
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Request permission with timeout
      await _requestPermission().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('FCM permission request timed out');
        },
      );

      // Get FCM token with timeout and error handling
      final token = await getToken().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          debugPrint('FCM token request timed out');
          return null;
        },
      );
      debugPrint('FCM Token: $token');

      // Configure message handlers (this is always safe)
      _configureMessageHandlers();

      _initialized = true;
      debugPrint('FCM service initialized successfully');
    } catch (e) {
      debugPrint('FCM initialization failed: $e');
      // Still mark as initialized to prevent retry loops
      // App can function without FCM
      _initialized = true;
    }
  }

  // Request notification permission
  Future<void> _requestPermission() async {
    try {
      final settings = await _messaging
          .requestPermission(
            alert: true,
            announcement: false,
            badge: true,
            carPlay: false,
            criticalAlert: false,
            provisional: false,
            sound: true,
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('FCM permission request timed out');
              throw Exception('FCM permission request timed out');
            },
          );
      debugPrint('FCM Permission Status: ${settings.authorizationStatus}');
    } catch (e) {
      debugPrint('Error requesting FCM permissions: $e');
    }
  }

  // Get FCM token
  Future<String?> getToken() async {
    try {
      return await _messaging.getToken().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('FCM getToken timed out');
          return null;
        },
      );
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
      // Common error in emulators - Firebase Installations Service unavailable
      if (e.toString().contains(
        'Firebase Installations Service is unavailable',
      )) {
        debugPrint('This is normal in emulators without Google Play Services');
      }
      return null;
    }
  }

  // Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      debugPrint('Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('Error subscribing to topic $topic: $e');
    }
  }

  // Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      debugPrint('Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('Error unsubscribing from topic $topic: $e');
    }
  }

  // Configure message handlers
  void _configureMessageHandlers() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background message tap
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessageTap);

    // Handle app launched from terminated state via notification
    _handleAppLaunchedFromNotification();
  }

  // Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('Received foreground message: ${message.messageId}');

    // Convert to local notification and show
    final notification = _convertToNotificationModel(message);
    _localNotifications.showNotification(notification);
  }

  // Handle background message tap
  void _handleBackgroundMessageTap(RemoteMessage message) {
    debugPrint('Background message tapped: ${message.messageId}');

    // TODO: Handle navigation based on notification data
    _handleNotificationTap(message.data);
  }

  // Handle app launched from notification
  void _handleAppLaunchedFromNotification() {
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        debugPrint('App launched from notification: ${message.messageId}');
        _handleNotificationTap(message.data);
      }
    });
  }

  // Convert FCM message to NotificationModel
  NotificationModel _convertToNotificationModel(RemoteMessage message) {
    final type = message.data['type'] != null
        ? NotificationType.fromId(message.data['type'])
        : NotificationType.systemUpdate;

    final priority = message.data['priority'] != null
        ? NotificationPriority.fromString(message.data['priority'])
        : NotificationPriority.normal;

    return NotificationModel(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? 'Notification',
      body: message.notification?.body ?? '',
      type: type,
      createdAt: DateTime.now(),
      priority: priority,
      isLocal: false,
      data: message.data,
      imageUrl:
          message.notification?.android?.imageUrl ??
          message.notification?.apple?.imageUrl,
    );
  }

  // Handle notification tap navigation
  void _handleNotificationTap(Map<String, dynamic> data) {
    // TODO: Implement navigation based on notification data
    final type = data['type'];
    final actionUrl = data['action_url'];

    debugPrint('Handling notification tap - Type: $type, Action: $actionUrl');

    // Add navigation logic here based on your app's routing
  }

  // Send token to server (for admin to send targeted notifications)
  Future<void> updateTokenOnServer(String userId) async {
    final token = await getToken();
    if (token == null) return;

    // TODO: Send token to your backend/Firestore
    // This allows admins to send targeted notifications to specific users
    debugPrint('TODO: Update token on server for user: $userId, token: $token');
  }
}

// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('Background message received: ${message.messageId}');

  // Handle background message processing here
  // Note: UI operations are not available in background handler
}
