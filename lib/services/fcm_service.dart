import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants/app_constants.dart';

// Background handler — top level required
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Background message: ${message.messageId}');
}

class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Initialize everything
  Future<void> initialize() async {
    await _requestPermission();
    await _setForegroundOptions();
    await _saveToken();
    _listenForeground();
    _handleBackgroundTap();
  }

  // Request permission
  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    print('FCM permission: ${settings.authorizationStatus}');
  }

  // Show notifications when app is open
  Future<void> _setForegroundOptions() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  // Save FCM token to Firestore
  Future<void> _saveToken() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final token = await _messaging.getToken();
      if (token == null) return;

      print('FCM Token: $token');

      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .collection(AppConstants.fcmTokensCollection)
          .doc('primary')
          .set({
            'token': token,
            'platform': 'android',
            'createdAt': FieldValue.serverTimestamp(),
          });

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) async {
        await FirebaseFirestore.instance
            .collection(AppConstants.usersCollection)
            .doc(uid)
            .collection(AppConstants.fcmTokensCollection)
            .doc('primary')
            .set({
              'token': newToken,
              'platform': 'android',
              'createdAt': FieldValue.serverTimestamp(),
            });
      });
    } catch (e) {
      print('Token save error: $e');
    }
  }

  // Listen when app is open
  void _listenForeground() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
    });
  }

  // Handle notification tap
  void _handleBackgroundTap() {
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      print('Notification tapped: ${message.data}');
    });
  }

  // Show notification — Firebase handles display automatically
  // This prints to console during development
  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    print('──────────────────────────');
    print('📢 Notification');
    print('   Title: $title');
    print('   Body:  $body');
    print('──────────────────────────');
  }
}

// Global singleton
final fcmService = FCMService();
