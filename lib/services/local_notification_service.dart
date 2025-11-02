import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // Icon mặc định
    const initializationSettingsIOS = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS);

    await _notificationsPlugin.initialize(
      initializationSettings,
      // Xử lý khi người dùng nhấn vào thông báo (optional)
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Xử lý chuyển hướng đến trang đơn hàng...
      },
    );
  }

  // ⭐️ Hiển thị thông báo khi ứng dụng đang mở (Foreground)
  static void display(RemoteMessage message) {
    try {
      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      const notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          "order_channel", // ID Kênh
          "Cập nhật Đơn hàng",
          channelDescription: "Thông báo về trạng thái đơn hàng của bạn.",
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

      _notificationsPlugin.show(
        id,
        message.notification?.title,
        message.notification?.body,
        notificationDetails,
        payload: message.data['orderId'], // Truyền OrderId qua payload
      );
    } catch (e) {
      print('Error displaying local notification: $e');
    }
  }
}