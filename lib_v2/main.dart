import 'package:flutter/material.dart';

import 'widgets/bottom_navbar.dart';
import 'screens/home_page.dart';
import 'screens/analytics_screen.dart';
import 'screens/wallet_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/plus_button.dart';
import 'screens/login_screen.dart';
import 'screens/add_expense_screen.dart';
import 'screens/account_transfer_screen.dart';
import 'screens/add_planned_payment_screen.dart';
import 'db/db_helper.dart';
import 'utils/prefs.dart';
import 'utils/theme.dart';

export 'utils/theme.dart'; // themeMode, toggleDarkMode, TrueColors

Future<void> main() async {
  // Needed before using plugins (like sqflite) before runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Opens kaagapay.db (and creates it with demo data the first time).
  await DbHelper.db;

  // Start in the mode that was saved last time.
  if (await AppPrefs.getDarkMode()) themeMode.value = ThemeMode.dark;

  // Quick check in the Debug Console that the demo data is there.
  for (final table in ['users', 'accounts', 'categories', 'transactions']) {
    debugPrint('$table: ${await DbHelper.countRows(table)} rows');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the app whenever Dark Mode is switched.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          // The default light theme in both modes (the screens keep their
          // own colours); darkModeFilter turns it dark (see above).
          theme: ThemeData(),
          darkTheme: ThemeData(),
          builder: (context, screen) {
            if (mode != ThemeMode.dark) return screen!;
            return ColorFiltered(colorFilter: darkModeFilter, child: screen);
          },
          home: child,
        );
      },
      child: const LoginScreen(),
    );
  }
}

// The app shell: the four tabs plus the bottom navigation bar.
// Only one MainScreen exists at a time, so it uses one fixed GlobalKey.
// That key lets any screen switch tabs with MainScreen.goToTab(context, index).
class MainScreen extends StatefulWidget {
  MainScreen() : super(key: _shellKey);

  static final GlobalKey<_MainScreenState> _shellKey =
      GlobalKey<_MainScreenState>();

  // Closes every screen opened on top of the shell (for example Quick Access)
  // and shows the tab: 0 Home, 1 Analytics, 2 Wallet, 3 Profile.
  static void goToTab(BuildContext context, int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _shellKey.currentState?.changeTab(index);
  }

  // Switches to the Analytics tab and picks its Expenses or Unpaid view.
  static void goToAnalytics(BuildContext context, {required bool unpaid}) {
    goToTab(context, 1);
    AnalyticsScreen.showView(unpaid: unpaid);
  }

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  // True while the + menu is open (its moving X replaces the real +).
  bool menuOpen = false;

  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
    // The tabs stay alive in the IndexedStack, so refresh Home when it
    // is shown again (another tab may have changed the data).
    if (index == 0) HomePage.reload();
    if (index == 1) AnalyticsScreen.reload();
    if (index == 2) Wallet.reload();
  }

  // Opens the + menu. When a bubble is tapped, the menu closes and gives
  // back which one; then the matching screen opens. Home reloads after.
  Future<void> openQuickActions() async {
    // Find where the + button is, so the menu can turn that + into the X.
    Rect? plusRect;
    final plusBox =
        BottomNavBar.plusKey.currentContext?.findRenderObject() as RenderBox?;
    if (plusBox != null && plusBox.hasSize) {
      plusRect = plusBox.localToGlobal(Offset.zero) & plusBox.size;
    }

    setState(() => menuOpen = true);
    final choice = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      // No dark dim: QuickActionsScreen draws its own white gradient.
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        // Show the real + again only when the X has fully turned back
        // into the + (the closing animation is finished).
        animation.addStatusListener((status) {
          if (status == AnimationStatus.dismissed && mounted) {
            setState(() => menuOpen = false);
          }
        });
        return QuickActionsScreen(animation: animation, plusRect: plusRect);
      },
      // No fade for the whole menu: QuickActionsScreen animates its own
      // parts (the bubbles fade, the + turns into the X).
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return child;
      },
    );
    if (!mounted || choice == null) return;

    Widget screen;
    if (choice == QuickActionsScreen.addExpense) {
      screen = const AddExpenseScreen();
    } else if (choice == QuickActionsScreen.addPlannedPayment) {
      screen = const AddPlannedPaymentScreen();
    } else if (choice == QuickActionsScreen.accountTransfer) {
      screen = const AccountTransferScreen();
    } else {
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    HomePage.reload();
    Wallet.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // IndexedStack keeps every tab alive, so a tab keeps its state
      // when the user switches away and comes back.
      body: IndexedStack(
        index: selectedIndex,
        children: [
          HomePage(),
          AnalyticsScreen(),
          Wallet(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: selectedIndex,
        onTap: changeTab,
        onAddPressed: openQuickActions,
        hidePlus: menuOpen,
      ),
    );
  }
}
