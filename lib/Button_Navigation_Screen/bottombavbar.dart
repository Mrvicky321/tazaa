import 'package:flutter/material.dart';
import 'package:tazaa_news/Button_Navigation_Screen/profile_screen.dart';


import 'create_screen.dart';
import 'discover_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {

  int _selectedIndex = 0;

  List<Widget> screens = [

    HomeScreen(),
    DiscoverScreen(),
    CreateScreen(),
    NotificationsScreen(),
    ProfileScreen()
  ];

  void _onTapedItem(int index){
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(

          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.red,
          unselectedItemColor: Colors.grey,
          items: [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_sharp),
                label: "Home"
            ),

            BottomNavigationBarItem(
                icon: Icon(Icons.explore_outlined),
                label: "Discover"
            ),

            BottomNavigationBarItem(
                icon: Icon(Icons.add_circle_outline),
                label: "Create"
            ),

            BottomNavigationBarItem(
                icon: Icon(Icons.notifications_outlined),
                label: "Notifications"
            ),

            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                label: "Profile"
            ),
          ],

          onTap: _onTapedItem,
          currentIndex: _selectedIndex,

        ),
      ),
    );
  }
}