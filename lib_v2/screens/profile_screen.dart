import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db/db_helper.dart';
import '../utils/session.dart';
import 'all_accounts_screen.dart';
import 'link_account_screen.dart';
import '../widgets/screen_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // The signed-in user's first account (lowest id), shown as "Account No.:".
  // Null while loading, or if the user has no account.
  Map<String, dynamic>? myAccount;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final userId = Session.user?['id'];
    final accounts = await DbHelper.getAccounts(); // ordered by id
    if (!mounted) return;
    final mine = accounts.where((a) => a['user_id'] == userId);
    setState(() => myAccount = mine.isEmpty ? null : mine.first);
  }

  // "Carlo Mendoza" -> "CM" (shown in the round picture).
  static String initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  Future<void> copyAccountNumber(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final number = myAccount?['account_number'] as String?;
    if (number == null) {
      messenger.removeCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('You have no account yet')),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: number));
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('Account number $number copied')),
    );
  }

  // Manage Accounts and Link Accounts open their screens; every other tile
  // is not built yet.
  Future<void> onTileTap(BuildContext context, String label) async {
    final name = label.replaceAll('\n', ' ');
    if (name == 'Manage Accounts' || name == 'Link Accounts') {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => name == 'Manage Accounts'
              ? const AllAccountsScreen()
              : const LinkAccountScreen(),
        ),
      );
      load(); // an account may have been added, renamed or deleted
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text('$name is coming soon')));
  }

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

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1E529E);
    const cardBgColor = Color(0xFFE5ECF6);

    // The signed-in user (set by the Login screen).
    final user = Session.user;
    final fullName = (user?['full_name'] as String?) ?? '';
    final phone = user?['phone'] as String?;
    final age = user?['age'] as int?;
    final gender = user?['gender'] as String?;
    final accountNumber = myAccount == null
        ? 'No account yet'
        : '${myAccount!['account_number']} · ${myAccount!['name']}';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The same header as every main screen (see ScreenHeader).
                    ScreenHeader(title: 'PROFILE', onQuickAccessClosed: load),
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
                                  border: Border.all(
                                    color: primaryColor,
                                    width: 3,
                                  ),
                                ),
                                // The app works offline, so the picture is
                                // the user's initials instead of a photo
                                // from the internet.
                                child: CircleAvatar(
                                  radius: 38,
                                  backgroundColor: Colors.white,
                                  child: Text(
                                    initials(fullName),
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fullName.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      phone ?? 'No phone number',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'AGE: ${age ?? '-'}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      (gender ?? '-').toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Copy account number',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => copyAccountNumber(context),
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  color: primaryColor,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Account No.:',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: primaryColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    accountNumber,
                                    style: const TextStyle(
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
                    _buildGrid(context, services, cardBgColor, primaryColor),
                    const SizedBox(height: 20),

                    // Section 2: Transaction
                    _buildSectionTitle('TRANSACTION'),
                    const SizedBox(height: 10),
                    _buildGrid(
                      context,
                      transactions,
                      cardBgColor,
                      primaryColor,
                    ),
                    const SizedBox(height: 20),

                    // Section 3: Card Management
                    _buildSectionTitle('CARD MANAGEMENT'),
                    const SizedBox(height: 10),
                    _buildGrid(
                      context,
                      cardManagement,
                      cardBgColor,
                      primaryColor,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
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

  Widget _buildGrid(
    BuildContext context,
    List<Map<String, dynamic>> items,
    Color cardBg,
    Color primary,
  ) {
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
        return GestureDetector(
          onTap: () => onTileTap(context, items[index]['label'] as String),
          child: _tile(items[index], cardBg, primary),
        );
      },
    );
  }

  Widget _tile(Map<String, dynamic> item, Color cardBg, Color primary) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item['icon'] as IconData, size: 34, color: primary),
          const SizedBox(height: 6),
          Text(
            item['label'] as String,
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
  }
}
