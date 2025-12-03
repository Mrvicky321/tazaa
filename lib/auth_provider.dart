import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:tazaa_news/services/auth_service.dart';

import 'Button_Navigation_Screen/bottombavbar.dart';

class AuthProvider extends ChangeNotifier {


  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final AuthService _service = AuthService();

  final registerName = TextEditingController();
  final registerEmail = TextEditingController();
  final registerPassword = TextEditingController();

  bool isLoading = false;
  String _name = "";
  String _email = "";
  String? _profileImagePath;
  String? _token;
  int? _userId;

  String get name => _name;
  String get email => _email;
  String? get profileImagePath => _profileImagePath;
  String? get token => _token;
  int? get userId => _userId;

  // Base URL
  final String baseUrl = "https://tazaa-news.onrender.com";

  // ==========================================================
  // SAVE USER DATA LOCALLY
  // ==========================================================
  Future<void> _saveUserLocal({
    required String token,
    required int id,
    required String name,
    required String email,
    String? profilePath,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);
    await prefs.setInt("userId", id);
    await prefs.setString("name", name);
    await prefs.setString("email", email);
    if (profilePath != null) {
      await prefs.setString("profileImage", profilePath);
    }
  }

  // ==========================================================
  // LOAD USER DATA WHEN APP OPENS
  // ==========================================================
  Future<void> getData() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString("token");
    _userId = prefs.getInt("userId");
    _name = prefs.getString("name") ?? "";
    _email = prefs.getString("email") ?? "";
    _profileImagePath = prefs.getString("profileImage");

    notifyListeners();
  }

  // // ==========================================================
  // // LOGIN
  // // ==========================================================
  // Future<String?> login(String email, String password) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse("$baseUrl/api/user/login"),
  //       headers: {"Content-Type": "application/json"},
  //       body: jsonEncode({"email": email, "password": password}),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       _token = data["token"];
  //
  //       // Decode token to fetch user info
  //       final decoded = _decodeJwt(_token!);
  //       _userId = decoded['id'];
  //       _name = decoded['name'];
  //       _email = decoded['email'];
  //
  //       await _saveUserLocal(
  //         token: _token!,
  //         id: _userId!,
  //         name: _name,
  //         email: _email,
  //       );
  //
  //       notifyListeners();
  //       return null;
  //     } else {
  //       return "Invalid email or password";
  //     }
  //   } catch (e) {
  //     return "Error: $e";
  //   }
  // }
  //
  // // ==========================================================
  // // REGISTER
  // // ==========================================================
  // Future<String?> register(String name, String email, String password) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse("$baseUrl/api/user/register"),
  //       headers: {"Content-Type": "application/json"},
  //       body: jsonEncode({
  //         "name": name,
  //         "email": email,
  //         "password": password,
  //       }),
  //     );
  //
  //     if (response.statusCode == 201) {
  //       return null;
  //     } else if (response.statusCode == 409) {
  //       return "Email already registered";
  //     } else {
  //       return "Registration failed";
  //     }
  //   } catch (e) {
  //     return "Error: $e";
  //   }
  // }

  // ---------------- LOGIN ----------------
  Future<void> loginNow(BuildContext context) async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      showMessage(context, "Email & Password required");
      return;
    }

    isLoading = true;
    notifyListeners();

    final result = await _service.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    isLoading = false;
    notifyListeners();

    if (result["status"] == 200) {
      final token = result["body"]["token"];

      final decoded = _decodeJwt(token);

      _token = token;
      _userId = decoded["id"];
      _name = decoded["name"] ?? "";
      _email = decoded["email"] ?? "";

      await _saveUserLocal(
        token: _token!,
        id: _userId!,
        name: _name,
        email: _email,
      );

      notifyListeners();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => BottomNavBar()),
      );
    } else {
      showMessage(context, result["body"]["message"] ?? "Login Failed!");
    }
  }


  // ---------------- REGISTER ----------------
  Future<void> registerNow(BuildContext context) async {
    if (registerName.text.isEmpty ||
        registerEmail.text.isEmpty ||
        registerPassword.text.isEmpty) {
      showMessage(context, "All fields required");
      return;
    }

    isLoading = true;
    notifyListeners();

    final result = await _service.register(
      registerName.text.trim(),
      registerEmail.text.trim(),
      registerPassword.text.trim(),
    );

    isLoading = false;
    notifyListeners();

    if (result["status"] == 200 || result["status"] == 201) {
      showMessage(context, "Account Created! Please Login.");
      Navigator.pop(context);
    } else {
      showMessage(context, result["body"]["message"] ?? "Register Failed!");
    }
  }

  // ==========================================================
  // UPDATE PROFILE
  // ==========================================================
  Future<String?> updateProfile({String? newName, String? newEmail, File? image}) async {
    try {
      final uri = Uri.parse("$baseUrl/api/user/profile");
      final request = http.MultipartRequest("POST", uri);

      request.fields['id'] = _userId.toString();

      if (image != null) {
        request.files.add(await http.MultipartFile.fromPath("profilePic", image.path));
      }

      if (newName != null) _name = newName;
      if (newEmail != null) _email = newEmail;

      final streamed = await request.send();
      final response = await streamed.stream.bytesToString();

      final data = jsonDecode(response);

      if (streamed.statusCode == 200) {
        if (image != null) {
          _profileImagePath = "$baseUrl/${data['path']}";
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("name", _name);
        await prefs.setString("email", _email);
        if (_profileImagePath != null) {
          await prefs.setString("profileImage", _profileImagePath!);
        }

        notifyListeners();
        return null;
      } else {
        return "Update failed";
      }
    } catch (e) {
      return "Error: $e";
    }
  }

  // ==========================================================
  // LOGOUT
  // ==========================================================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _token = null;
    _userId = null;
    _name = "";
    _email = "";
    _profileImagePath = null;

    notifyListeners();
  }

  // ==========================================================
  // JWT DECODE
  // ==========================================================
  Map<String, dynamic> _decodeJwt(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return {};

    final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    return jsonDecode(payload);
  }

  void showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

}
