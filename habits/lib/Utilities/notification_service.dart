import 'package:flutter_local_notifications/flutter_local_notifications.dart';

//Ignore this class. Notification purpose only.

class NotificationServices {
  FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final AndroidInitializationSettings _androidInitializationSettings =
      const AndroidInitializationSettings('logo');

  void initialiseNotifications() async {
    InitializationSettings initializationSettings =
        InitializationSettings(android: _androidInitializationSettings);
    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
    _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestPermission();
  }

  void sendNotification(String title, String body) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails('channelId', 'channelName');

    NotificationDetails notificationDetails =
        const NotificationDetails(android: androidNotificationDetails);

    await _flutterLocalNotificationsPlugin.show(
        1, title, body, notificationDetails);
  }

  void scheduleNotification(String title, String body) async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails('channelId', 'channelName');

    NotificationDetails notificationDetails =
        const NotificationDetails(android: androidNotificationDetails);
    await _flutterLocalNotificationsPlugin.periodicallyShow(
        1, title, body, RepeatInterval.daily, notificationDetails,
        androidAllowWhileIdle: true);
  }

  void stopNotification() async {
    await _flutterLocalNotificationsPlugin.cancel(1);
  }
}
