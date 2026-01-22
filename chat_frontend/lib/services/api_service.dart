import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  /* ================= GET ALL USERS ================= */
  static Future<List> getAllUsers(String myId) async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/user/all/$myId"),
      );

      final data = jsonDecode(response.body);
      return data["users"] ?? [];
    } catch (e) {
      print("getAllUsers error: $e");
      return [];
    }
  }

  /* ================= GET 1-1 CHAT HISTORY ================= */
  static Future<List> getMessages(String myId, String friendId) async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/messages/$myId/$friendId"),
      );

      final data = jsonDecode(response.body);
      return data["messages"] ?? [];
    } catch (e) {
      print("getMessages error: $e");
      return [];
    }
  }

  /* ================= CREATE GROUP ================= */
  static Future<void> createGroup(
    String name,
    String adminId,
    List members,
  ) async {
    try {
      await http.post(
        Uri.parse("${ApiConfig.baseUrl}/api/group/create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "adminId": adminId,
          "members": members,
        }),
      );
    } catch (e) {
      print("createGroup error: $e");
    }
  }

  /* ================= GET MY GROUPS ================= */
  static Future<List> getMyGroups(String userId) async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/group/my/$userId"),
      );

      final data = jsonDecode(response.body);
      return data["groups"] ?? [];
    } catch (e) {
      print("getMyGroups error: $e");
      return [];
    }
  }

  /* ================= SAVE FCM TOKEN ================= */
static Future<void> saveFcmToken(String userId, String token) async {
  try {
    await http.post(
      Uri.parse("${ApiConfig.baseUrl}/api/user/save-fcm"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": userId,
        "token": token,
      }),
    );
  } catch (e) {
    print("❌ saveFcmToken error: $e");
  }
}


  /* ================= GET GROUP MESSAGES ================= */
  static Future<List> getGroupMessages(String groupId) async {
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/api/messages/group/$groupId"),
      );

      final data = jsonDecode(response.body);
      return data["messages"] ?? [];
    } catch (e) {
      print("getGroupMessages error: $e");
      return [];
    }
  }
}
