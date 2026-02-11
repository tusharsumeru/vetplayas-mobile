import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Simple wrapper around flutter_local_notifications to show foreground banners.
class LocalNotificationHelper {
  LocalNotificationHelper._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'digitail_default_channel',
    'General Notifications',
    description: 'General app notifications',
    importance: Importance.high,
  );

  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(initSettings);

    // Ensure channel exists on Android.
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  static Future<void> showSimpleNotification({
    required String title,
    required String body,
  }) async {
    // Use BigTextStyle so the notification is expandable (dropdown): when user
    // expands it, the full title and message are shown instead of being truncated.
    final bigTextStyle = BigTextStyleInformation(
      body,
      contentTitle: title,
      summaryText: '',
      htmlFormatBigText: false,
      htmlFormatContentTitle: false,
      htmlFormatSummaryText: false,
    );

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: bigTextStyle,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }
}


