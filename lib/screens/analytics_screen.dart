import 'package:flutter/material.dart';
import 'analytics_exp_screen.dart';
import 'analytics_unp_screen.dart';
import '../widgets/bottom_navbar.dart';
import 'home_page.dart';
import 'wallet_screen.dart';
import 'profile_screen.dart';
import 'plus_button.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

// Controls which Analytics screen is displayed.
class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _showUnpaid = false;

  void navigateToPage(int index) {
    if (index == 1) {
      return; // Already on Analytics
    }

    Widget? page;

    switch (index) {
      case 0:
        page = const HomePage();
        break;

      case 1:
        page = const AnalyticsScreen();
        break;

      case 2:
        page = const Wallet();
        break;

      case 3:
        page = ProfileScreen(
          onQuickAccessTap: () {
            // Quick access action can be added later.
          },
        );
        break;

      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => page!,
      ),
    );
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: _showUnpaid
        ? AnalyticsUnpScreen(
            onExpenseTap: () {
              setState(() {
                _showUnpaid = false;
              });
            },
          )
        : AnalyticsExpScreen(
            onUnpaidTap: () {
              setState(() {
                _showUnpaid = true;
              });
            },
          ),
    bottomNavigationBar: BottomNavBar(
      currentIndex: 1,
      onTap: (index) {
        navigateToPage(index);
      },
      onAddPressed: () {
        showGeneralDialog(
          context: context,
          barrierDismissible: true,
          barrierLabel: 'Close',
          barrierColor: Colors.black.withValues(alpha: 0.4), // .withOpacity() is deprecated in newer Flutter
          transitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (context, animation, secondaryAnimation) {
            return const QuickActionsScreen();
          },
        );
      },
    ),
  );
}
}
