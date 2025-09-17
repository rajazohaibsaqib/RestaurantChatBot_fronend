import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:restaurant_chatbot/global.dart';

class ApiService {
  static const String baseUrl = "http://127.0.0.1:5000"; // Change to hosted IP if needed

  // Create or fetch user
  static Future<bool> createOrFetchUser(String name, String contact, String email) async {
    final url = Uri.parse('$baseUrl/users');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'contact': contact,
        'email': email,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      currentuser = data['user_id'];
      return true;
    } else {
      print('Failed to create user: ${response.body}');
      return false;
    }
  }

  // Send message to chatbot
  static Future<Map<String, String>?> sendChatMessage(String message, {required int userId}) async {
    final url = Uri.parse('$baseUrl/chat');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'message': message,
        'user_id': userId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'text': data['response'],
      };
    } else {
      print('Chat API error: ${response.body}');
      return null;
    }
  }

  // Get full chat history of the user
  // In ApiService
static Future<List<Map<String, String>>> getFullChatHistory(int userId) async {
  final url = Uri.parse('$baseUrl/chat_history/$userId');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body) as List;
    return data.map<Map<String, String>>((item) {
      return {
        "sender": item['sender'] ?? '',
        "text": item['text'] ?? '',
        "timestamp": item['timestamp'] ?? '',
      };
    }).toList();
  } else {
    print('Failed to fetch chat history: ${response.body}');
    return [];
  }
}
static Future<List<dynamic>?> getOrderHistory(int userId) async {
  final url = Uri.parse('$baseUrl/order_history/$userId');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    return null;
  }
}

}
