import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/format.dart';
import 'account_detail_screen.dart';
import 'verification_screen.dart';
import '../widgets/screen_header.dart';

// One Wallet for the whole app, so MainScreen can ask it to reload.
final GlobalKey<_WalletState> _walletKey = GlobalKey<_WalletState>();

class Wallet extends StatefulWidget {
  Wallet() : super(key: _walletKey);

  // Reads the accounts again (used when the Wallet tab is shown again,
  // or after a transfer).
  static void reload() => _walletKey.currentState?.load();

  @override
  State<Wallet> createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  static const Color blue = Color(0xFF2055A5);

  bool loading = true;
  List<Map<String, dynamic>> accounts = [];
  // INCOME / EXPENSES THIS MONTH of each account, by account id.
  Map<int, ({double income, double expenses})> summaries = {};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final rows = await DbHelper.getAccounts();
    final newSummaries = <int, ({double income, double expenses})>{};
    for (final account in rows) {
      final id = account['id'] as int;
      newSummaries[id] = await DbHelper.accountMonthSummary(id);
    }
    if (!mounted) return;
    setState(() {
      accounts = rows;
      summaries = newSummaries;
      loading = false;
    });
  }

  // "Carlo Mendoza" -> "Carlo"
  String firstName(Object? fullName) {
    final name = (fullName as String? ?? '').trim();
    return name.isEmpty ? '' : name.split(' ').first;
  }

  // PIN first, then the account's transactions. Reload after coming back.
  Future<void> openAccount(Map<String, dynamic> account) async {
    final verified = await Verification.ask(context);
    if (!verified || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AccountDetailScreen(account: account),
      ),
    );
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                const SizedBox(height: 12),
                // The same header as every main screen (see ScreenHeader).
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ScreenHeader(
                    title: 'WALLET',
                    onQuickAccessClosed: load,
                  ),
                ),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.only(left: 14),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ACCOUNTS',
                      style: TextStyle(fontSize: 16, color: blue),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(),
                  )
                else if (accounts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      'No accounts yet',
                      style: TextStyle(color: blue),
                    ),
                  )
                else
                  for (final account in accounts) ...[
                    accountCard(account),
                    const SizedBox(height: 15),
                  ],
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget accountCard(Map<String, dynamic> account) {
    final summary = summaries[account['id'] as int];
    final balance = (account['balance'] as num).toDouble();

    return GestureDetector(
      onTap: () => openAccount(account),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Color(0xFF17458E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${account['name']} - ${firstName(account['owner_name'])}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${formatNumber(balance)}  PHP',
                    style: const TextStyle(fontSize: 30, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 50,
            decoration: const BoxDecoration(
              color: Color(0xFFD8E3F4),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                summaryColumn('INCOME THIS MONTH', summary?.income ?? 0),
                Container(width: 1, height: 36, color: blue),
                summaryColumn('EXPENSES THIS MONTH', summary?.expenses ?? 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryColumn(String label, double amount) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: blue)),
        Text(
          '${formatNumber(amount)}   PHP',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: blue,
          ),
        ),
      ],
    );
  }
}
