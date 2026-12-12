import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/category_style.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/session.dart';
import 'analytics_widgets.dart';

// Analytics, UNPAID view: every unpaid bill, one donut slice, legend dot
// and card per bill, biggest first. Tapping a card offers "Mark as paid".
class AnalyticsUnpScreen extends StatefulWidget {
  final VoidCallback? onExpenseTap;

  const AnalyticsUnpScreen({super.key, this.onExpenseTap});

  // Bills often share a category (all demo bills are "Bills & Fees"), so
  // each bill gets its own colour from this list to tell the slices apart.
  static const List<Color> sliceColors = [
    Color(0xFFFFE6A0),
    Color(0xFFFF985A),
    Color(0xFF8ABFE8),
    Color(0xFF9BD487),
    Color(0xFFF58ABC),
    Color(0xFF9B3DC4),
    Color(0xFFFFD84A),
    Color(0xFFB4E7FA),
  ];

  @override
  State<AnalyticsUnpScreen> createState() => _AnalyticsUnpScreenState();
}

class _AnalyticsUnpScreenState extends State<AnalyticsUnpScreen> {
  bool loading = true;
  List<Map<String, dynamic>> bills = [];

  double get grandTotal =>
      bills.fold(0, (sum, b) => sum + (b['amount'] as num).toDouble());

  Color colorOf(int index) =>
      AnalyticsUnpScreen.sliceColors[index %
          AnalyticsUnpScreen.sliceColors.length];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final rows = await DbHelper.unpaidItems();
    if (!mounted) return;
    setState(() {
      bills = rows;
      loading = false;
    });
  }

  // Asks first, then pays the bill (DbHelper.markAsPaid) and reloads.
  Future<void> offerMarkAsPaid(Map<String, dynamic> bill) async {
    // Only the owner of the bill's account may pay it.
    if (!Session.owns(bill['account_user_id'])) {
      showError(
        context,
        'Only ${Session.firstName(bill['account_owner_name'])} can pay '
        'bills from ${bill['account_name']}',
      );
      return;
    }
    final amount = (bill['amount'] as num).toDouble();
    final due = bill['due_date'] as String?;
    final recurring = bill['recurring'] == 1;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          '${bill['title']}',
          style: const TextStyle(color: kaagaBlue, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${formatPeso(amount)}'
          '${due == null ? '' : ' · Due ${formatDate(due)}'}'
          ' · ${bill['account_name'] ?? ''}\n\n'
          'Mark as paid? The amount will be taken from the account.'
          '${recurring ? ' Next month\'s bill will be added.' : ''}',
          style: const TextStyle(color: kaagaBlue, fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: kaagaBlue)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Mark as paid',
              style: TextStyle(color: kaagaBlue, fontWeight: FontWeight.bold),
            ),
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

  @override
  Widget build(BuildContext context) {
    final total = grandTotal;

    // Like the Figma: everything down to the EXPENSE / UNPAID switch stays
    // still; only the cards under it scroll.
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AnalyticsHeader(),
                Text(
                  formatPeso(total),
                  style: const TextStyle(
                    color: kaagaBlue,
                    fontSize: 43,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: SizedBox(
                    height: 215,
                    child: Center(
                      child: AnalyticsDonutChart(
                        values: [
                          for (final b in bills)
                            (b['amount'] as num).toDouble(),
                        ],
                        colors: [
                          for (var i = 0; i < bills.length; i++) colorOf(i),
                        ],
                        size: 198,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (!loading && bills.isEmpty)
                  const AnalyticsNoData()
                else
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 18,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < bills.length; i++)
                          AnalyticsLegendDot(
                            bills[i]['title'] as String,
                            colorOf(i),
                            dotSize: 14,
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 38),
                Center(
                  child: AnalyticsSwitch(
                    unpaidSelected: true,
                    onExpenseTap: widget.onExpenseTap ?? () {},
                    onUnpaidTap: load, // already here: just refresh
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(17, 0, 17, 50),
              child: Column(
                children: [
                  for (var i = 0; i < bills.length; i++)
                    AnalyticsItemCard(
                      title: bills[i]['title'] as String,
                      amount: formatPeso(
                        (bills[i]['amount'] as num).toDouble(),
                      ),
                      percent: percentText(
                        (bills[i]['amount'] as num).toDouble(),
                        total,
                      ),
                      icon: categoryIcon(bills[i]['category_icon'] as String?),
                      iconColor: colorOf(i),
                      onTap: () => offerMarkAsPaid(bills[i]),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
