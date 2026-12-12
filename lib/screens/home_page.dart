
import 'package:flutter/material.dart';
import 'analytics_screen.dart';
import 'wallet_screen.dart';
import 'profile_screen.dart';
import 'month.dart';
import 'plus_button.dart';
import 'quick_access_screen.dart';
import '../widgets/bottom_navbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color primaryBlue = Color(0xFF2055AC);
  static const Color lightBlue = Color(0xFFD7E8FA);
  static const Color cardBlue = Color(0xFFDCE5F3);
  static const Color shoppingPink = Color(0xFFDE4F70);

  int selectedIndex = 0;

  void navigateToPage(int index) {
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
        // Center Add button is handled separately.
        return;
    }

    if (index == selectedIndex) {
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
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // HEADER
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Hi Carlo!',
                      style: TextStyle(
                        color: primaryBlue,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ChooseMonthScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.calendar_month_outlined,
                      color: primaryBlue,
                      size: 39,
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuickAccessScreen(
                            onProfileTap: () {
                              // This is called when the arrow up inside QuickAccessScreen is clicked
                              Navigator.pop(context); // Closes the quick access screen back to Home
                            },
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: primaryBlue,
                      size: 39,
                    ),
                  ),
                ],
              ),

              Container(
                height: 2,
                width: double.infinity,
                color: primaryBlue,
              ),

              const SizedBox(height: 8),

              // BALANCE
              const Text(
                'Balance',
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 18,
                ),
              ),

              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: const Text(
                  '₱ 30,950.25',
                  style: TextStyle(
                    color: primaryBlue,
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    height: 1.0,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // EXPENSES AND UNPAID SUMMARY
              Row(
                children: [
                  Expanded(
                    child: summaryCard(
                      title: 'EXPENSES',
                      amount: '₱ 127,175',
                      backgroundColor: lightBlue,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: summaryCard(
                      title: 'UNPAID',
                      amount: '₱ 15,250',
                      backgroundColor: Colors.white,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 23),

              Container(
                height: 1,
                width: double.infinity,
                color: primaryBlue,
              ),

              const SizedBox(height: 10),

              // TRANSACTION DATE AND DAILY TOTAL
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'JUNE 3',
                          style: TextStyle(
                            color: primaryBlue,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),

                        Text(
                          'TODAY',
                          style: TextStyle(
                            color: primaryBlue,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Text(
                    '₱ 12,845',
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 30,
                      height: 1,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // TRANSACTION CARDS
              transactionCard(
                category: 'EDUCATION',
                categoryIcon: Icons.school_outlined,
                categoryColor: primaryBlue,
                description: 'TUITION',
                source: 'ISAT - U CASHIER ACCOUNT',
                amount: '₱ 8,500',
              ),

              const SizedBox(height: 22),

              transactionCard(
                category: 'SHOPPING',
                categoryIcon: Icons.shopping_cart_outlined,
                categoryColor: shoppingPink,
                description: 'GROCERIES',
                source: 'SM SUPERMARKET',
                amount: '₱ 2,345',
              ),

              const SizedBox(height: 22),

              transactionCard(
                category: 'ENTERTAINMENT',
                categoryIcon: Icons.play_circle_outline,
                categoryColor: const Color(0xFF4388C8),
                description: 'NETFLIX FAMILY SUBSCRIPTION',
                source: 'NETFLIX CORP.',
                amount: '₱ 2,000',
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomNavBar(
        currentIndex: selectedIndex,

        onTap: (index) {
          navigateToPage(index);
        },

        onAddPressed: () {
          showGeneralDialog(
            context: context,
            barrierDismissible: true,
            barrierLabel: 'Close',
            barrierColor: Colors.black.withOpacity(0.4),
            transitionDuration: const Duration(milliseconds: 200),
            pageBuilder: (context, animation, secondaryAnimation) {
              return const QuickActionsScreen();
            },
          );
        },
      ),
    );
  }

  // SUMMARY CARD
  Widget summaryCard({
    required String title,
    required String amount,
    required Color backgroundColor,
  }) {
    return Container(
      height: 98,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(
          color: primaryBlue,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(21),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: primaryBlue,
              fontSize: 15,
            ),
          ),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(
                color: primaryBlue,
                fontSize: 31,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // TRANSACTION CARD
  Widget transactionCard({
    required String category,
    required IconData categoryIcon,
    required Color categoryColor,
    required String description,
    required String source,
    required String amount,
  }) {
    return Container(
      width: double.infinity,
      height: 104,
      padding: const EdgeInsets.fromLTRB(11, 10, 12, 9),
      decoration: BoxDecoration(
        color: cardBlue,
        borderRadius: BorderRadius.circular(21),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          // CATEGORY AND DESCRIPTION
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: category == 'ENTERTAINMENT' ? 168 : 145,
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 9),
                decoration: BoxDecoration(
                  color: categoryColor,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Row(
                  children: [
                    Icon(
                      categoryIcon,
                      color: Colors.white,
                      size: 21,
                    ),

                    const SizedBox(width: 6),

                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          category,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: primaryBlue,
                      fontSize: 15,
                      height: 1.05,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // SOURCE AND AMOUNT
          Row(
            children: [
              const Icon(
                Icons.near_me_outlined,
                color: primaryBlue,
                size: 17,
              ),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 11,
                  ),
                ),
              ),

              const SizedBox(width: 6),

              Text(
                amount,
                style: const TextStyle(
                  color: primaryBlue,
                  fontSize: 23,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
