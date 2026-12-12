import 'package:flutter/material.dart'; 


import 'widgets/bottom_navbar.dart';
import 'screens/profile_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quick_access_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  bool showQuickAccess = false;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const AnalyticsScreen(),
      const Wallet(),

      ProfileScreen(
        onQuickAccessTap: () {
          setState(() {
            showQuickAccess = true;
          });
        },
      ),
    ];

    return Scaffold(
      body: showQuickAccess
          ? QuickAccessScreen(
              onProfileTap: () {
                setState(() {
                  showQuickAccess = false;
                });
              },
            )
          : screens[selectedIndex],

      bottomNavigationBar: BottomNavBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
            showQuickAccess = false;
          });
        },
        onAddPressed: () {
          debugPrint('Add button clicked!');
        },
      ),
    );
  }
}

