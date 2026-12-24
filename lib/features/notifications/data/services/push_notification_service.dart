
import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

class PushNotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<String>? _tokenSubscription;

  // Request notification permission.
  Future<NotificationSettings> requestPermission() {
    return _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // Initialize Firebase Messaging.
  Future<void> initialize({
    required void Function(String token) onToken,
    required void Function(RemoteMessage message) onMessage,
  }) async {
    await requestPermission();

    // Listen for token registration before registering the device.
    _tokenSubscription ??= _messaging.onRegistered.listen(onToken);

    // Listen for foreground messages.
    _foregroundSubscription ??=
        FirebaseMessaging.onMessage.listen(onMessage);

    // Register this device with Firebase Messaging.
    await _messaging.register();
  }

  // Clean up listeners.
  Future<void> dispose() async {
    await _foregroundSubscription?.cancel();
    await _tokenSubscription?.cancel();

    _foregroundSubscription = null;
    _tokenSubscription = null;
  }
}
