import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/profile_model.dart';

class ProfileApiService {
  static const String _baseUrl =
      "https://tazaa-news.onrender.com/api/user/profile";

  static Future<ProfileModel?> getProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ProfileModel.fromJson(data['user']);
      }
    } catch (e) {
      print("Profile API Error: $e");
    }
    return null;
  }
}
