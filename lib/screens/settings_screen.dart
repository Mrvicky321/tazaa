import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tazaa_news/screens/login_screen.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _autoplayEnabled = false;
  String _selectedLanguage = 'English';
  String _selectedDistrict = 'Patna Rural';
  final List<String> _districts = [
    'Patna Rural',
    'Patna Urban',
    'Bhojpur',
    'Buxar',
    'Rohtas'
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _autoplayEnabled = prefs.getBool('autoplay_enabled') ?? false;
      _selectedLanguage = prefs.getString('language') ?? 'English';
      _selectedDistrict = prefs.getString('district') ?? 'Patna Rural';
    });
  }

  Future<void> _saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language);
    setState(() {
      _selectedLanguage = language;
    });
  }

  Future<void> _saveDistrict(String district) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('district', district);
    setState(() {
      _selectedDistrict = district;
    });
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Log Out'),
          content: const Text('Are you sure you want to log out?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text(
                'Log Out',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showDeactivateConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Deactivate Account'),
          content: const Text(
              'Are you sure? This will permanently delete all your data and cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text(
                'Deactivate',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                await Provider.of<AuthProvider>(context, listen: false).logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showLanguageSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text('English'),
                value: 'English',
                groupValue: _selectedLanguage,
                onChanged: (value) {
                  if (value != null) {
                    _saveLanguage(value);
                    Navigator.of(context).pop();
                  }
                },
              ),
              RadioListTile<String>(
                title: const Text('हिन्दी'),
                value: 'Hindi',
                groupValue: _selectedLanguage,
                onChanged: (value) {
                  if (value != null) {
                    _saveLanguage(value);
                    Navigator.of(context).pop();
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDistrictSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select District'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _districts.length,
              itemBuilder: (context, index) {
                return RadioListTile<String>(
                  title: Text(_districts[index]),
                  value: _districts[index],
                  groupValue: _selectedDistrict,
                  onChanged: (value) {
                    if (value != null) {
                      _saveDistrict(value);
                      Navigator.of(context).pop();
                    }
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _shareApp() {
    Share.share('Check out the Tazaa News app! Your source for the latest news.');
  }

  void _sendFeedback() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'feedback@tazaanews.com',
      query: 'subject=App Feedback',
    );
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    }
  }

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This feature is coming soon!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: ListView(
        children: [


          // General Settings
          _buildSectionHeader('General'),
          _buildSwitchTile(
            title: 'Notifications',
            icon: Icons.notifications_none,
            value: _notificationsEnabled,
            onChanged: (value) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('notifications_enabled', value);
              setState(() => _notificationsEnabled = value);
            },
          ),
          _buildSwitchTile(
            title: 'Autoplay',
            icon: Icons.play_circle_outline,
            value: _autoplayEnabled,
            onChanged: (value) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('autoplay_enabled', value);
              setState(() => _autoplayEnabled = value);
            },
          ),
          _buildNavigationTile(
            title: 'Change District',
            icon: Icons.location_on_outlined,
            value: _selectedDistrict,
            onTap: _showDistrictSelectionDialog,
          ),
          _buildNavigationTile(
            title: 'Language',
            icon: Icons.language_outlined,
            value: _selectedLanguage,
            onTap: _showLanguageSelectionDialog,
          ),
          const Divider(height: 30),

          // About Section
          _buildSectionHeader('About'),
          _buildNavigationTile(title: 'Share this app', icon: Icons.share_outlined, onTap: _shareApp),
          _buildNavigationTile(title: 'Feedback', icon: Icons.feedback_outlined, onTap: _sendFeedback),
          _buildNavigationTile(title: 'Terms & Conditions', icon: Icons.article_outlined, onTap: () => _launchURL('https://example.com/terms')),
          _buildNavigationTile(title: 'Privacy Policy', icon: Icons.privacy_tip_outlined, onTap: () => _launchURL('https://example.com/privacy')),
          _buildNavigationTile(title: 'Intellectual Property Policy', icon: Icons.gavel_outlined, onTap: () => _launchURL('https://example.com/ip')),
          _buildNavigationTile(title: 'Publisher Information', icon: Icons.business_center_outlined, onTap: _showComingSoon),
          _buildNavigationTile(title: 'Community Guidelines', icon: Icons.people_alt_outlined, onTap: () => _launchURL('https://example.com/community')),
          _buildNavigationTile(title: 'Account Verification Form', icon: Icons.verified_user_outlined, onTap: _showComingSoon),

          const Divider(height: 30),

          // Account Section
          _buildSectionHeader('Account'),
          _buildNavigationTile(
            title: 'Logout',
            icon: Icons.logout_outlined,
            onTap: () => _showLogoutConfirmation(context),
          ),
          _buildNavigationTile(
            title: 'Deactivate Account',
            icon: Icons.person_off_outlined,
            onTap: () => _showDeactivateConfirmation(context),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey.shade700,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade600),
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.red,
      ),
    );
  }

  Widget _buildNavigationTile({
    required String title,
    required IconData icon,
    String? value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade600),
      title: Text(title),
      trailing: (value == null && title != 'Logout' && title != 'Deactivate Account')
          ? const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey)
          : Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              value,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          const SizedBox(width: 8),
         // const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }
}
