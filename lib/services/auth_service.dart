import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl = "https://tazaa-news.onrender.com/api/user";

  // ---------------- REGISTER ----------------
  Future<Map<String, dynamic>> register(String name, String email, String pass) async {
    final url = Uri.parse("$baseUrl/register");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email.toLowerCase(),
        "password": pass,
      }),
    );

    return {
      "status": response.statusCode,
      "body": jsonDecode(response.body)
    };
  }

  // ---------------- LOGIN ----------------
  Future<Map<String, dynamic>> login(String email, String pass) async {
    final url = Uri.parse("$baseUrl/login");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email.toLowerCase(),
        "password": pass,
      }),

    );

    return {
      "status": response.statusCode,
      "body": jsonDecode(response.body)
    };
  }
}
