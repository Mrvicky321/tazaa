import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tazaa_news/Button_Navigation_Screen/bottombavbar.dart';
import 'package:tazaa_news/screens/login_screen.dart';
import 'package:tazaa_news/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateUser();
  }

  Future<void> _navigateUser() async {
    // Wait for a few seconds to show the splash screen
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return; // Check if the widget is still in the tree

    final prefs = await SharedPreferences.getInstance();

    // Check if onboarding is complete
    final bool onboardingComplete = prefs.getBool('onboarding_complete') ?? false;

    if (!onboardingComplete) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    } else {
      // Check if user is logged in
      final bool isLoggedIn = prefs.getBool('login_status_key') ?? false;
      if (isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BottomNavBar()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(5.0),
                  decoration: BoxDecoration(
                    color: Colors.red[400],
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: const Text(
                    'TAZAA',
                    style: TextStyle(
                        fontSize: 40.0, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "NEWS",
                  style: TextStyle(
                      fontSize: 40, color: Colors.black, fontWeight: FontWeight.bold),
                )
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              "Latest News, always fresh",
              style: TextStyle(
                  fontSize: 19, color: Colors.black54, fontWeight: FontWeight.bold),
            )
          ],
        ),
      ),
    );
  }
}
