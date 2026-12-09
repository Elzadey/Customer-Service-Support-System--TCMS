
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:voxtel/firebase_options.dart';

// Must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // The notification was received while the app was in the background.
  // We can add custom handling here later.
}

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> initialize() async {
    // Handle notifications while the app is open.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground notification: ${message.notification?.title}');
    });

    // Handle the user tapping a notification.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification opened: ${message.data}');
    });

    // Handle a notification that opened the app from a terminated state.
    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      print('App opened from notification: ${initialMessage.data}');
    }

    // Save the token when an authenticated user is available.
    _auth.authStateChanges().listen((user) async {
      if (user != null) {
        await _saveTokenIfPermissionGranted();
      }
    });

    // Update Firestore whenever FCM rotates the device token.
    _messaging.onTokenRefresh.listen((newToken) async {
      final user = _auth.currentUser;

      if (user != null) {
        await _saveToken(user.uid, newToken);
      }
    });
  }

  Future<void> requestPermissionAndSaveToken() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      final user = _auth.currentUser;

      if (user != null) {
        final token = await _messaging.getToken();

        if (token != null) {
          await _saveToken(user.uid, token);
        }
      }
    }
  }

  Future<void> _saveTokenIfPermissionGranted() async {
    final settings = await _messaging.getNotificationSettings();

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      final user = _auth.currentUser;

      if (user != null) {
        final token = await _messaging.getToken();

        if (token != null) {
          await _saveToken(user.uid, token);
        }
      }
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    await _firestore.collection('users').doc(uid).set({
      'fcmToken': token,
    }, SetOptions(merge: true));
  }
}
