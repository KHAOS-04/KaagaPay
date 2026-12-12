import 'package:flutter/material.dart';

import 'analytics_exp_screen.dart';
import 'analytics_unp_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  // Only one AnalyticsScreen exists (inside MainScreen), so it uses one fixed
  // GlobalKey. That key lets other screens pick the Expenses or Unpaid view.
  AnalyticsScreen() : super(key: _analyticsKey);

  static final GlobalKey<_AnalyticsScreenState> _analyticsKey =
      GlobalKey<_AnalyticsScreenState>();

  // true = Unpaid view, false = Expenses view.
  static void showView({required bool unpaid}) {
    _analyticsKey.currentState?.setView(unpaid);
  }

  // Reads the data again (used when the Analytics tab is opened).
  static void reload() {
    _analyticsKey.currentState?.reload();
  }

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

// Controls which Analytics screen is displayed.
class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _showUnpaid = false;

  // Changing this gives the view a new key, so Flutter builds a fresh one
  // whose initState loads the data again.
  int _loadCount = 0;

  void reload() {
    setState(() => _loadCount++);
  }

  void setView(bool unpaid) {
    setState(() {
      _showUnpaid = unpaid;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _showUnpaid
          ? AnalyticsUnpScreen(
              key: ValueKey('unpaid $_loadCount'),
              onExpenseTap: () => setView(false),
            )
          : AnalyticsExpScreen(
              key: ValueKey('expense $_loadCount'),
              onUnpaidTap: () => setView(true),
            ),
    );
  }
}
