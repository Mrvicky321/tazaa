import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tazaa_news/Button_Navigation_Screen/saved_screen.dart';
import 'package:tazaa_news/provider/profile_provider.dart';
import 'package:tazaa_news/screens/edit_profile_screen.dart';
import 'package:tazaa_news/screens/settings_screen.dart';
import '../auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _savedArticlesCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);

    await authProvider.getData(); // Load token
    if (authProvider.token != null) {
      await profileProvider.getProfile(authProvider.token!);
    }

    await _updateSavedCount();
  }

  Future<void> _updateSavedCount() async {
    final prefs = await SharedPreferences.getInstance();
    final savedArticles = prefs.getStringList('saved_articles') ?? [];
    if (mounted) {
      setState(() {
        _savedArticlesCount = savedArticles.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);

    ImageProvider? backgroundImage;
    final profilePic = profileProvider.profile?.profilePic;
    if (profilePic != null && profilePic.isNotEmpty) {
      backgroundImage = NetworkImage(profilePic);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadInitialData,
          child: ListView(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Profile", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.settings, size: 26),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SettingsScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Profile Info
              profileProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.grey,
                            backgroundImage: backgroundImage,
                            child: backgroundImage == null ? const Icon(Icons.person, size: 45, color: Colors.white) : null,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            profileProvider.profile?.name ?? "User Name",
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            profileProvider.profile?.email ?? "user@email.com",
                            style: const TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                              );
                              _loadInitialData();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey.shade200,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            child: const Text("Edit Profile"),
                          ),
                        ],
                      ),
                    ),

              const SizedBox(height: 20),
              // Counts
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const _CountItem(title: "Followers", count: "1.2k"),
                  const _CountItem(title: "Following", count: "150"),
                  _CountItem(title: "Saved", count: _savedArticlesCount.toString()),
                ],
              ),
              const SizedBox(height: 20),
              // Tabs
              SizedBox(
                height: 50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const _TabButton(label: "My Posts", selected: true),
                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SavedScreen()),
                        );
                        _updateSavedCount();
                      },
                      child: const _TabButton(label: "Saved Articles"),
                    ),
                  ],
                ),
              ),
              // Empty State
              const Padding(
                padding: EdgeInsets.only(top: 50.0),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.article_outlined, size: 80, color: Colors.grey),
                      SizedBox(height: 10),
                      Text(
                        "No articles published yet",
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountItem extends StatelessWidget {
  final String title;
  final String count;
  const _CountItem({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  const _TabButton({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: selected ? Colors.red : Colors.grey,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        if (selected)
          Container(
            margin: const EdgeInsets.only(top: 3),
            height: 3,
            width: 50,
            color: Colors.red,
          )
      ],
    );
  }
}
