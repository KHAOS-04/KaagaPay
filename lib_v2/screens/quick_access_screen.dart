import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/prefs.dart';
import '../widgets/form_widgets.dart';
import 'budgets_screen.dart';
import 'categories_screen.dart';
import 'planned_payments_screen.dart';
import 'search_results_screen.dart';
import 'settings_screen.dart';
import '../widgets/screen_header.dart';

class QuickAccessScreen extends StatefulWidget {
  const QuickAccessScreen({super.key});

  static const String shareText =
      'Try KaagaPay, the smarter way to send love home!';

  // Every tab's down-arrow button calls this to open Quick Access.
  // It returns when Quick Access closes, so the caller can await it and reload.
  static Future<void> open(BuildContext context) {
    // Quick Access drops down from the top, and slides back up to close.
    return Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const QuickAccessScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slide = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween(
              begin: const Offset(0, -1),
              end: Offset.zero,
            ).animate(slide),
            child: child,
          );
        },
      ),
    );
  }

  @override
  State<QuickAccessScreen> createState() => _QuickAccessScreenState();
}

class _QuickAccessScreenState extends State<QuickAccessScreen> {
  final searchController = TextEditingController();
  double savingsGoal = AppPrefs.defaultSavingsGoal;
  ({String name, double amount})? budget;
  double spent = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Savings goal, monthly budget and this month's paid expenses.
  Future<void> load() async {
    final goal = await AppPrefs.getSavingsGoal();
    final saved = await AppPrefs.getBudget();
    final total = await BudgetsScreen.spentThisMonth();
    if (!mounted) return;
    setState(() {
      savingsGoal = goal;
      budget = saved;
      spent = total;
    });
  }

  // Opens a screen, then reloads (the budget or data may have changed).
  Future<void> open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    load();
  }

  void search(String text) {
    if (text.trim().isEmpty) {
      showError(context, 'Type something to search');
      return;
    }
    open(SearchResultsScreen(query: text.trim()));
  }

  // A plain (not red or green) message.
  void showInfo(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> share() async {
    final copied = await showDialog<bool>(
      context: context,
      builder: (context) => const _ShareDialog(),
    );
    if (copied == true && mounted) showSuccess(context, 'Copied');
  }

  Future<void> editSavingsGoal() async {
    final goal = await showDialog<double>(
      context: context,
      builder: (context) =>
          MessageLayer(child: _SavingsGoalDialog(current: savingsGoal)),
    );
    if (goal == null) return;
    await AppPrefs.setSavingsGoal(goal);
    if (!mounted) return;
    setState(() => savingsGoal = goal);
    showSuccess(context, 'Savings goal saved');
  }

  final List<Map<String, dynamic>> items = const [
    {'label': 'Settings', 'icon': Icons.settings_outlined},
    {'label': 'Categories', 'icon': Icons.grid_view_rounded},
    {'label': 'Dark Mode', 'icon': Icons.nightlight_round},
    {'label': 'Planned\nPayments', 'icon': Icons.history_toggle_off},
    {'label': 'Share\nKaagaPay', 'icon': Icons.share_outlined},
    {'label': 'Analytics', 'icon': Icons.pie_chart_outline},
    {'label': 'Budgets', 'icon': Icons.account_balance_wallet_outlined},
    {'label': 'Loans', 'icon': Icons.account_balance_outlined},
  ];

  void onTileTap(BuildContext context, String label) {
    if (label == 'Analytics') {
      // Closes Quick Access and shows the Analytics tab.
      MainScreen.goToTab(context, 1);
      return;
    }
    if (label == 'Planned\nPayments') {
      open(const PlannedPaymentsScreen());
    } else if (label == 'Settings') {
      open(const SettingsScreen());
    } else if (label == 'Categories') {
      open(const CategoriesScreen());
    } else if (label == 'Budgets') {
      open(const BudgetsScreen());
    } else if (label == 'Dark Mode') {
      toggleDarkMode().then((_) {
        if (!context.mounted) return;
        showInfo(
          themeMode.value == ThemeMode.dark
              ? 'Dark mode is on'
              : 'Dark mode is off',
        );
      });
    } else if (label == 'Share\nKaagaPay') {
      share();
    } else if (label == 'Loans') {
      showInfo('Loans are coming soon');
    }
  }

  // Monthly budget minus this month's paid expenses; null without a budget.
  double? get leftToSpend => budget == null ? null : budget!.amount - spent;

  String get leftToSpendText {
    final left = leftToSpend;
    if (left == null) return 'Set a budget';
    return '${left < 0 ? '-' : ''}${formatNumber(left.abs())} Php';
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1E529E);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The same header as the main screens, with the arrow up.
              const ScreenHeader(title: 'KaagaPay', quickAccessOpen: true),
              const SizedBox(height: 20),

              // Search Bar
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: primaryColor, width: 1.5),
                ),
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: search,
                  decoration: const InputDecoration(
                    hintText: 'SEARCH TRANSACTIONS...',
                    hintStyle: TextStyle(
                      color: Color(0xFF8DA3C4),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    prefixIcon: Icon(Icons.search, color: primaryColor),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Quick Access Title
              const Text(
                'QUICK ACCESS',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),

              // Quick Access Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () =>
                        onTileTap(context, items[index]['label'] as String),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            color: primaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            items[index]['icon'] as IconData,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          items[index]['label'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Divider
              Container(height: 1.5, color: primaryColor),
              const SizedBox(height: 16),

              // Savings Goal Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Text(
                    'SAVINGS GOAL',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  // Tap the goal to change it.
                  Flexible(
                    child: GestureDetector(
                      onTap: editSavingsGoal,
                      child: Text.rich(
                        textAlign: TextAlign.right,
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${formatNumber(savingsGoal)} ',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                            const TextSpan(
                              text: 'Php ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: primaryColor,
                              ),
                            ),
                            const WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Left to Spend Field
              Container(
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: primaryColor, width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'LEFT TO SPEND',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => open(const BudgetsScreen()),
                        child: Text(
                          leftToSpendText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: leftToSpend != null && leftToSpend! < 0
                                ? Colors.red.shade700
                                : primaryColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// "Share KaagaPay": every button copies the same invitation.
class _ShareDialog extends StatelessWidget {
  const _ShareDialog();

  static const List<({String name, IconData icon})> apps = [
    (name: 'Facebook', icon: Icons.facebook),
    (name: 'Messenger', icon: Icons.message_outlined),
    (name: 'Instagram', icon: Icons.camera_alt_outlined),
    (name: 'WhatsApp', icon: Icons.chat_outlined),
    (name: 'Copy link', icon: Icons.link),
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Share KaagaPay',
        style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '"${QuickAccessScreen.shareText}"',
            style: TextStyle(color: formBlue, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 14),
          for (final app in apps)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: formBlue,
                  side: const BorderSide(color: formBlue),
                  minimumSize: const Size.fromHeight(46),
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () async {
                  await Clipboard.setData(
                    const ClipboardData(text: QuickAccessScreen.shareText),
                  );
                  if (context.mounted) Navigator.pop(context, true);
                },
                icon: Icon(app.icon),
                label: Text(app.name),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close', style: TextStyle(color: formBlue)),
        ),
      ],
    );
  }
}

// Tap SAVINGS GOAL: type a new goal. Closes with the new amount.
class _SavingsGoalDialog extends StatefulWidget {
  final double current;

  const _SavingsGoalDialog({required this.current});

  @override
  State<_SavingsGoalDialog> createState() => _SavingsGoalDialogState();
}

class _SavingsGoalDialogState extends State<_SavingsGoalDialog> {
  late final controller = TextEditingController(
    text: formatNumber(widget.current).replaceAll(',', ''),
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void save() {
    final goal = readAmount(controller);
    if (goal == null || goal <= 0) {
      showError(context, 'Enter a savings goal above 0');
      return;
    }
    Navigator.pop(context, goal);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Savings goal',
        style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
      ),
      content: AmountField(controller: controller),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: formBlue)),
        ),
        TextButton(
          onPressed: save,
          child: const Text(
            'Save',
            style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
