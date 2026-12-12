import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/format.dart';
import '../widgets/form_widgets.dart';

// One account's paid expenses and transfers, newest first.
// Money out is red, money in (transfers received) is green.
// Opened from a Wallet card after the PIN check.
class AccountDetailScreen extends StatefulWidget {
  final Map<String, dynamic> account;

  const AccountDetailScreen({super.key, required this.account});

  static const Color moneyIn = Color(0xFF2E7D32);
  static const Color moneyOut = Color(0xFFC62828);

  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  bool loading = true;
  double balance = 0;
  List<Map<String, dynamic>> rows = [];

  int get accountId => widget.account['id'] as int;

  @override
  void initState() {
    super.initState();
    balance = (widget.account['balance'] as num).toDouble();
    load();
  }

  Future<void> load() async {
    final list = await DbHelper.accountTransactions(accountId);
    // Read the balance again: it may have changed since the Wallet loaded.
    final accounts = await DbHelper.getAccounts();
    final fresh = accounts.where((a) => a['id'] == accountId);
    if (!mounted) return;
    setState(() {
      rows = list;
      if (fresh.isNotEmpty) {
        balance = (fresh.first['balance'] as num).toDouble();
      }
      loading = false;
    });
  }

  // A received transfer shows who sent it.
  String titleOf(Map<String, dynamic> row) {
    if (row['money_in'] == 1) {
      return 'Transfer from ${row['from_owner_name'] ?? 'another account'}';
    }
    return row['title'] as String? ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormTitle('${account['name']}'.toUpperCase()),
              const SizedBox(height: 18),

              // Balance card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: formCardBlue,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: formBlue),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${account['owner_name'] ?? ''} · '
                      '${account['account_number'] ?? ''}',
                      style: const TextStyle(color: formBlue, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Balance',
                      style: TextStyle(color: formBlue, fontSize: 14),
                    ),
                    Text(
                      formatPeso(balance),
                      style: const TextStyle(
                        color: formBlue,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'TRANSACTIONS',
                style: TextStyle(color: formBlue, fontSize: 16),
              ),
              const SizedBox(height: 8),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (rows.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No transactions yet',
                      style: TextStyle(color: formHint, fontSize: 16),
                    ),
                  ),
                )
              else
                for (final row in rows) transactionRow(row),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(34, 8, 34, 36),
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: RoundBackButton(onTap: () => Navigator.pop(context)),
          ),
        ),
      ),
    );
  }

  Widget transactionRow(Map<String, dynamic> row) {
    final moneyIn = row['money_in'] == 1;
    final amount = (row['amount'] as num).toDouble();
    final date = row['date'] as String;
    final color = moneyIn
        ? AccountDetailScreen.moneyIn
        : AccountDetailScreen.moneyOut;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFD8E3F4))),
      ),
      child: Row(
        children: [
          Icon(
            moneyIn ? Icons.south_west : Icons.north_east,
            color: color,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleOf(row),
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${formatDate(date)} · ${formatTime(date)}',
                  style: const TextStyle(color: formHint, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            '${moneyIn ? '+' : '-'} ${formatPeso(amount)}',
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
