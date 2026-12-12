import 'package:flutter/material.dart';
import 'home_page.dart';
import 'analytics_screen.dart';
import 'wallet_screen.dart';
import 'plus_button.dart';
import 'quick_access_screen.dart';
import '../widgets/bottom_navbar.dart';

class ProfileScreen extends StatelessWidget {
  final VoidCallback onQuickAccessTap;

  const ProfileScreen({
    super.key,
    required this.onQuickAccessTap,
  });

  final List<Map<String, dynamic>> services = const [
    {'label': 'QR Codes', 'icon': Icons.qr_code_2_rounded},
    {'label': 'My\nStatements', 'icon': Icons.description_outlined},
    {'label': 'Foreign\nExchange', 'icon': Icons.currency_exchange},
  ];

  final List<Map<String, dynamic>> transactions = const [
    {'label': 'Cardless\nWithdrawal', 'icon': Icons.phonelink_ring_outlined},
    {'label': 'Reorder\nCheckbook', 'icon': Icons.edit_note_rounded},
    {'label': 'Stop Payment\nOrder', 'icon': Icons.subtitles_off_outlined},
  ];

  final List<Map<String, dynamic>> cardManagement = const [
    {'label': 'Card Control', 'icon': Icons.credit_card},
    {'label': 'Link Accounts', 'icon': Icons.link_rounded},
    {'label': 'Manage\nAccounts', 'icon': Icons.style_outlined},
  ];

  void navigateToPage(BuildContext context, int index) {
    if (index == 3) return;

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
        page = ProfileScreen(onQuickAccessTap: () {});
        break;
    }

    if (page != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => page!),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1E529E);
    const cardBgColor = Color(0xFFE5ECF6);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PROFILE',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                            ),
                            Container(
                              height: 2,
                              width: 260,
                              color: primaryColor,
                            ),
                          ],
                        ),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: primaryColor, width: 2.5),
                          ),
                          child: IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => QuickAccessScreen(
                                      onProfileTap: () {
                                        Navigator.pop(context); // Closes the quick access screen
                                      },
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: primaryColor,
                                size: 39,
                              ),
                            ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // User Profile Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: primaryColor, width: 3),
                                ),
                                child: const CircleAvatar(
                                  radius: 38,
                                  backgroundImage: NetworkImage(
                                    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?fit=crop&w=300&q=80',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      'CARLO MENDOZA',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      '0909 911 2662',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'AGE: 50',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'MALE',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.copy_rounded,
                                color: primaryColor,
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'ID NO.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '123-4567-8910-K',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: const [
                                  Text(
                                    'EXP DATE:',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '10/28',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Section 1: Services
                    _buildSectionTitle('SERVICES'),
                    const SizedBox(height: 10),
                    _buildGrid(services, cardBgColor, primaryColor),
                    const SizedBox(height: 20),

                    // Section 2: Transaction
                    _buildSectionTitle('TRANSACTION'),
                    const SizedBox(height: 10),
                    _buildGrid(transactions, cardBgColor, primaryColor),
                    const SizedBox(height: 20),

                    // Section 3: Card Management
                    _buildSectionTitle('CARD MANAGEMENT'),
                    const SizedBox(height: 10),
                    _buildGrid(cardManagement, cardBgColor, primaryColor),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 3, 
        onTap: (index) => navigateToPage(context, index),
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1E529E),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildGrid(List<Map<String, dynamic>> items, Color cardBg, Color primary) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                items[index]['icon'] as IconData,
                size: 34,
                color: primary,
              ),
              const SizedBox(height: 6),
              Text(
                items[index]['label'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }


}