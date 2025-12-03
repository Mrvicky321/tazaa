import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// 1. Profile Model
// This class represents the structure of the user profile data from your API
class Profile {
  final String id;
  final String name;
  final String email;
  final String profilePic;

  Profile({
    required this.id,
    required this.name,
    required this.email,
    required this.profilePic,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profilePic: json['profilePic'] ?? '',
    );
  }
}

// 2. Profile Provider
// This class will fetch, hold, and notify about the user's profile data.
class ProfileProvider with ChangeNotifier {
  Profile? _profile;
  bool _isLoading = false;

  Profile? get profile => _profile;
  bool get isLoading => _isLoading;

  // Fetches the user profile from the server using a token
  Future<void> getProfile(String token) async {
    _isLoading = true;
    notifyListeners();

    final url = Uri.parse("https://tazaa-news.onrender.com/api/user/get-profile");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Sending the token for authorization
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _profile = Profile.fromJson(data['user']);
      } else {
        print("Failed to load profile: ${response.body}");
        _profile = null;
      }
    } catch (e) {
      print("Error fetching profile: $e");
      _profile = null;
    }

    _isLoading = false;
    notifyListeners();
  }
}
