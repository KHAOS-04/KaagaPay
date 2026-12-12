import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'month.dart';
import '../main.dart';
import '../db/db_helper.dart';
import '../utils/category_style.dart';
import '../utils/date_filter.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/session.dart';
import '../widgets/screen_header.dart';

class HomePage extends StatefulWidget {
  // Only one HomePage exists (inside MainScreen), so it uses one fixed
  // GlobalKey. That key lets MainScreen ask Home to reload its data.
  HomePage() : super(key: _homeKey);

  static final GlobalKey<_HomePageState> _homeKey = GlobalKey<_HomePageState>();

  static void reload() {
    _homeKey.currentState?.load();
  }

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color primaryBlue = Color(0xFF2055AC);
  static const Color lightBlue = Color(0xFFD7E8FA);
  static const Color cardBlue = Color(0xFFDCE5F3);

  // Data from the database (filled by load()).
  bool loading = true;
  double balance = 0;
  double expenseTotal = 0;
  double unpaidTotal = 0;
  List<Map<String, dynamic>> expenses = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  // Reads everything Home shows from the database.
  Future<void> load() async {
    final newBalance = await DbHelper.totalBalance();
    final newExpenseTotal = await DbHelper.paidExpenseTotal(
      DateFilter.from,
      DateFilter.to,
    );
    final newUnpaidTotal = await DbHelper.unpaidTotal();
    // Expenses AND transfers, so every peso that moved can be seen.
    final newExpenses = await DbHelper.historyBetween(
      DateFilter.from,
      DateFilter.to,
    );

    if (!mounted) return;
    setState(() {
      balance = newBalance;
      expenseTotal = newExpenseTotal;
      unpaidTotal = newUnpaidTotal;
      expenses = newExpenses;
      loading = false;
    });
  }

  // First word of the signed-in user's full name, e.g. "Carlo".
  String get firstName {
    final fullName = Session.user?['full_name'] as String? ?? '';
    final name = fullName.trim().split(' ').first;
    return name.isEmpty ? 'there' : name;
  }

  Future<void> openChooseMonth() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChooseMonthScreen()),
    );
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // The top (header, Balance, EXPENSES and UNPAID, down to the line)
      // stays still; only the transactions under the line scroll.
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER (the same on every main screen, see ScreenHeader)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ScreenHeader(
                      title: 'Hi $firstName!',
                      actions: [
                        IconButton(
                          tooltip: 'Choose month',
                          onPressed: openChooseMonth,
                          icon: const Icon(
                            Icons.calendar_month_outlined,
                            color: primaryBlue,
                            size: 38,
                          ),
                        ),
                      ],
                      onQuickAccessClosed: load,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // BALANCE (left) AND THE CHOSEN PERIOD (right)
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Balance',
                          style: TextStyle(color: primaryBlue, fontSize: 18),
                        ),
                      ),
                      GestureDetector(
                        onTap: openChooseMonth,
                        child: Text(
                          DateFilter.label,
                          style: const TextStyle(
                            color: primaryBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatPeso(balance),
                      style: const TextStyle(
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
                        child: GestureDetector(
                          onTap: () =>
                              MainScreen.goToAnalytics(context, unpaid: false),
                          child: summaryCard(
                            title: 'EXPENSES',
                            amount: formatPeso(expenseTotal),
                            backgroundColor: lightBlue,
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              MainScreen.goToAnalytics(context, unpaid: true),
                          child: summaryCard(
                            title: 'UNPAID',
                            amount: formatPeso(unpaidTotal),
                            backgroundColor: Colors.white,
                          ),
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
                ],
              ),
            ),

            // TRANSACTIONS, GROUPED BY DAY (the only part that scrolls)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: buildExpenseList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // EXPENSE LIST
  // ---------------------------------------------------------------------------

  List<Widget> buildExpenseList() {
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.all(30),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (expenses.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: Text(
              'No transactions in this period',
              style: TextStyle(color: primaryBlue, fontSize: 16),
            ),
          ),
        ),
      ];
    }

    // Group the expenses by day. They are already newest first, so the
    // days come out newest first too.
    final days = <String, List<Map<String, dynamic>>>{};
    for (final expense in expenses) {
      final day = (expense['date'] as String).substring(0, 10); // 2026-06-03
      days.putIfAbsent(day, () => []).add(expense);
    }

    final widgets = <Widget>[];
    days.forEach((day, dayExpenses) {
      double dayTotal = 0;
      var hasExpense = false;
      for (final expense in dayExpenses) {
        // A transfer only moves money inside the family, so like the
        // EXPENSES card the day total counts expenses only.
        if (expense['kind'] == 'transfer') continue;
        hasExpense = true;
        dayTotal += (expense['amount'] as num).toDouble();
      }

      if (widgets.isNotEmpty) widgets.add(const SizedBox(height: 26));
      // A day with only transfers shows no total (it would be ₱ 0).
      widgets.add(
        dateHeader(DateTime.parse(day), hasExpense ? dayTotal : null),
      );
      widgets.add(const SizedBox(height: 14));

      for (var i = 0; i < dayExpenses.length; i++) {
        if (i > 0) widgets.add(const SizedBox(height: 22));
        widgets.add(expenseCard(dayExpenses[i]));
      }
    });
    return widgets;
  }

  // "JUNE 3" with "TODAY", "YESTERDAY" or the weekday under it.
  Widget dateHeader(DateTime day, double? dayTotal) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(day).inDays;

    String subtitle;
    if (difference == 0) {
      subtitle = 'TODAY';
    } else if (difference == 1) {
      subtitle = 'YESTERDAY';
    } else if (day.year == now.year) {
      subtitle = DateFormat('EEEE').format(day).toUpperCase(); // WEDNESDAY
    } else {
      subtitle = DateFormat('EEEE, y').format(day).toUpperCase();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('MMMM d').format(day).toUpperCase(),
                style: const TextStyle(
                  color: primaryBlue,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),

              Text(
                subtitle,
                style: const TextStyle(color: primaryBlue, fontSize: 12),
              ),
            ],
          ),
        ),

        if (dayTotal != null)
          Text(
            formatPeso(dayTotal),
            style: const TextStyle(color: primaryBlue, fontSize: 30, height: 1),
          ),
      ],
    );
  }

  static const Color transferColor = Color(0xFF3F8F87);

  Widget expenseCard(Map<String, dynamic> expense) {
    if (expense['kind'] == 'transfer') return transferCard(expense);
    final category = (expense['category_name'] as String? ?? 'Other');
    final account = expense['account_name'] as String? ?? '';
    final date = expense['date'] as String;

    return GestureDetector(
      onTap: () => showDetails(expense),
      child: transactionCard(
        category: category.toUpperCase(),
        categoryIcon: categoryIcon(expense['category_icon'] as String?),
        categoryColor: categoryColor(expense['category_color'] as int?),
        description: (expense['title'] as String).toUpperCase(),
        source: '${formatTime(date)} · ${account.toUpperCase()}',
        amount: formatPeso((expense['amount'] as num).toDouble()),
      ),
    );
  }

  // A transfer in the history: "TRANSFER", who received it, and from which
  // account to which, e.g. "3:26 PM · BDO TO GCASH".
  Widget transferCard(Map<String, dynamic> transfer) {
    final date = transfer['date'] as String;
    final from = (transfer['account_name'] as String? ?? '').toUpperCase();
    final to = (transfer['to_account_name'] as String? ?? '').toUpperCase();
    return GestureDetector(
      onTap: () => showDetails(transfer),
      child: transactionCard(
        category: 'TRANSFER',
        categoryIcon: Icons.swap_horiz,
        categoryColor: transferColor,
        description: (transfer['title'] as String).toUpperCase(),
        source: '${formatTime(date)} · $from TO $to',
        amount: formatPeso((transfer['amount'] as num).toDouble()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DETAILS + DELETE
  // ---------------------------------------------------------------------------

  void showDetails(Map<String, dynamic> expense) {
    final date = expense['date'] as String;
    final description = expense['description'] as String? ?? '';
    final isTransfer = expense['kind'] == 'transfer';
    final owner = Session.firstName(expense['account_owner_name']);
    // Transfers are never deleted (everyone keeps the same history), and an
    // expense can only be deleted by the owner of its account.
    final canDelete = !isTransfer && Session.owns(expense['account_user_id']);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense['title'] as String,
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatPeso((expense['amount'] as num).toDouble()),
                  style: const TextStyle(color: primaryBlue, fontSize: 32),
                ),
                const SizedBox(height: 12),
                if (isTransfer) ...[
                  detailRow(
                    'From',
                    '${expense['account_name'] ?? '-'} · '
                        '${expense['account_owner_name'] ?? ''}',
                  ),
                  detailRow(
                    'To',
                    '${expense['to_account_name'] ?? '-'} · '
                        '${expense['to_owner_name'] ?? ''}',
                  ),
                ] else ...[
                  detailRow(
                    'Category',
                    expense['category_name'] as String? ?? '-',
                  ),
                  detailRow(
                    'Account',
                    '${expense['account_name'] ?? '-'} · '
                        '${expense['account_owner_name'] ?? ''}',
                  ),
                ],
                detailRow('Date', formatDate(date)),
                detailRow('Time', formatTime(date)),
                detailRow(
                  'Status',
                  (expense['status'] as String).toUpperCase(),
                ),
                if (description.isNotEmpty)
                  detailRow('Description', description),
                if (!canDelete) ...[
                  const SizedBox(height: 10),
                  Text(
                    isTransfer
                        ? 'Transfers stay in the history so the whole family '
                              'can see them.'
                        : 'Only $owner can delete this expense.',
                    style: const TextStyle(
                      color: Color(0xFF8DA3C4),
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryBlue,
                          side: const BorderSide(color: primaryBlue),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                    if (canDelete) const SizedBox(width: 12),
                    if (canDelete)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => confirmDelete(sheetContext, expense),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade700,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Delete'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF8DA3C4), fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: primaryBlue,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> confirmDelete(
    BuildContext sheetContext,
    Map<String, dynamic> expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: sheetContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          '"${expense['title']}" will be deleted and '
          '${formatPeso((expense['amount'] as num).toDouble())} '
          'goes back to ${expense['account_name'] ?? 'its account'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final error = await DbHelper.deleteTransaction(
      expense['id'] as int,
      userId: Session.userId, // checked again in the database
    );
    if (sheetContext.mounted) Navigator.pop(sheetContext);
    if (!mounted) return;
    if (error != null) {
      showError(context, error);
      return;
    }
    showSuccess(context, 'Expense deleted');
    load();
  }

  // ---------------------------------------------------------------------------
  // CARDS (same design as before)
  // ---------------------------------------------------------------------------

  // SUMMARY CARD
  Widget summaryCard({
    required String title,
    required String amount,
    required Color backgroundColor,
  }) {
    return Container(
      height: 98,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: primaryBlue, width: 1),
        borderRadius: BorderRadius.circular(21),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: primaryBlue, fontSize: 15)),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(color: primaryBlue, fontSize: 31),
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
              // TrueColors: the pill keeps its colour in dark mode.
              TrueColors(
                child: Container(
                  width: category == 'ENTERTAINMENT' ? 168 : 145,
                  height: 28,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Row(
                    children: [
                      Icon(categoryIcon, color: Colors.white, size: 21),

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
              const Icon(Icons.near_me_outlined, color: primaryBlue, size: 17),

              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: primaryBlue, fontSize: 11),
                ),
              ),

              const SizedBox(width: 6),

              Text(
                amount,
                style: const TextStyle(color: primaryBlue, fontSize: 23),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
