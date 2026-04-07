import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  FirebaseMessaging get _firebaseMessaging => FirebaseMessaging.instance;

  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<String?> getFCMToken() async {
    return await _firebaseMessaging.getToken();
  }

  // In a production app, push notifications are sent securely from a backend
  // using FCM HTTP v1 API. We provide a conceptual placeholder here since
  // the client-side shouldn't carry Server keys or auth JSON files.
  Future<void> sendPushNotification(String token, String title, String body) async {
    print('DEBUG: Trigger pushed notification to $token');
    print('Title: $title');
    print('Body: $body');
    // Implement HTTP POST to your cloud function or backend here.
  }
}
