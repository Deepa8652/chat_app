import 'package:firebase_messaging/firebase_messaging.dart';
import 'api_service.dart';

class FCMService {
  static Future<void> init(String userId) async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();

    String? token = await messaging.getToken();
    print("🔥 FCM TOKEN: $token");

    if (token != null) {
      await ApiService.saveFcmToken(userId, token);
    }
  }
}
