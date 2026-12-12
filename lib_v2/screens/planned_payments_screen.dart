import 'package:flutter/material.dart';

import 'add_planned_payment_screen.dart';
import '../db/db_helper.dart';
import '../utils/category_style.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/session.dart';
import '../utils/theme.dart';
import '../widgets/form_widgets.dart';

// "PLANNED PAYMENTS" list: unpaid bills, one-time and recurring.
class PlannedPaymentsScreen extends StatefulWidget {
  const PlannedPaymentsScreen({super.key});

  @override
  State<PlannedPaymentsScreen> createState() => _PlannedPaymentsScreenState();
}

class _PlannedPaymentsScreenState extends State<PlannedPaymentsScreen> {
  bool loading = true;
  List<Map<String, dynamic>> oneTime = [];
  List<Map<String, dynamic>> recurring = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final newOneTime = await DbHelper.unpaidList(false);
    final newRecurring = await DbHelper.unpaidList(true);
    if (!mounted) return;
    setState(() {
      oneTime = newOneTime;
      recurring = newRecurring;
      loading = false;
    });
  }

  double total(List<Map<String, dynamic>> bills) {
    double sum = 0;
    for (final bill in bills) {
      sum += (bill['amount'] as num).toDouble();
    }
    return sum;
  }

  Future<void> openAddForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddPlannedPaymentScreen()),
    );
    load();
  }

  Future<void> confirmMarkAsPaid(Map<String, dynamic> bill) async {
    // Only the owner of the bill's account may pay it.
    if (!Session.owns(bill['account_user_id'])) {
      showError(
        context,
        'Only ${Session.firstName(bill['account_owner_name'])} can pay '
        'bills from ${bill['account_name']}',
      );
      return;
    }
    final amount = formatPeso((bill['amount'] as num).toDouble());
    final isRecurring = bill['recurring'] == 1;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark as paid?'),
        content: Text(
          '$amount for ${bill['title']} will be taken from '
          '${bill['account_name'] ?? 'its account'}.'
          '${isRecurring ? '\n\nThe next one will be due a month later.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Mark as paid'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final error = await DbHelper.markAsPaid(
      bill['id'] as int,
      userId: Session.userId,
    );
    if (!mounted) return;
    if (error != null) {
      showError(context, error);
      return;
    }
    showSuccess(context, '${bill['title']} marked as paid');
    load();
  }

  // Deletes an unpaid bill (no money moves; a recurring one stops).
  Future<void> confirmDelete(Map<String, dynamic> bill) async {
    // Only the owner of the bill's account may delete it.
    if (!Session.owns(bill['account_user_id'])) {
      showError(
        context,
        'Only ${Session.firstName(bill['account_owner_name'])} can delete '
        'bills from ${bill['account_name']}',
      );
      return;
    }
    final isRecurring = bill['recurring'] == 1;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete planned payment?'),
        content: Text(
          '${bill['title']} '
          '(${formatPeso((bill['amount'] as num).toDouble())}) will be '
          'removed. No money is taken from any account.'
          '${isRecurring ? '\n\nIt will not come back next month.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final error = await DbHelper.deleteTransaction(
      bill['id'] as int,
      userId: Session.userId,
    );
    if (!mounted) return;
    if (error != null) {
      showError(context, error);
      return;
    }
    showSuccess(context, '${bill['title']} deleted');
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FormTitle('PLANNED PAYMENTS'),
              const SizedBox(height: 34),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                billGroup('One-time payments', oneTime),
                const SizedBox(height: 22),
                billGroup('Recurring payments', recurring),
              ],
            ],
          ),
        ),
      ),
      // The bottom bar sits in bottomNavigationBar, so SnackBars
      // appear above it instead of covering the buttons.
      bottomNavigationBar: LineBottomBar(
        onClose: () => Navigator.pop(context),
        buttonText: 'Add Planned Payments',
        onPressed: openAddForm,
      ),
    );
  }

  // One ExpansionTile card: title, "<total> PHP expenses", and its bills.
  Widget billGroup(String title, List<Map<String, dynamic>> bills) {
    return Container(
      decoration: BoxDecoration(
        color: formCardBlue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: formBlue),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        minTileHeight: 116,
        // No lines above and below the tile when it opens.
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: formBlue,
        collapsedIconColor: formBlue,
        tilePadding: const EdgeInsets.symmetric(horizontal: 20),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        title: Text(
          title,
          style: const TextStyle(
            color: formBlue,
            fontSize: 21,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 24),
          child: Text(
            '${formatNumber(total(bills))} PHP expenses',
            style: const TextStyle(color: formBlue, fontSize: 13),
          ),
        ),
        children: bills.isEmpty
            ? [
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Nothing to pay here',
                    style: TextStyle(color: formHint, fontSize: 15),
                  ),
                ),
              ]
            : [for (final bill in bills) billCard(bill)],
      ),
    );
  }

  Widget billCard(Map<String, dynamic> bill) {
    final due = DateTime.parse(bill['due_date'] as String);
    final now = DateTime.now();
    final overdue = due.isBefore(DateTime(now.year, now.month, now.day));

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          TrueColors(
            child: Icon(
              categoryIcon(bill['category_icon'] as String?),
              color: categoryColor(bill['category_color'] as int?),
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill['title'] as String,
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${overdue ? 'OVERDUE · ' : 'Due '}'
                  '${formatDate(bill['due_date'] as String)}'
                  ' · ${bill['account_name'] ?? ''}',
                  style: TextStyle(
                    color: overdue ? Colors.red.shade700 : formHint,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatPeso((bill['amount'] as num).toDouble()),
                  style: const TextStyle(color: formBlue, fontSize: 20),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // "Mark as paid" with "Delete" under it, both the same width.
          IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: () => confirmMarkAsPaid(bill),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: formBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Mark as paid'),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: () => confirmDelete(bill),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade700),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
