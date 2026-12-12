import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/format.dart';
import '../widgets/form_widgets.dart';

// Opened from the Quick Access search bar: every transaction whose title
// contains the searched text (title, date, amount), or "No results".
class SearchResultsScreen extends StatefulWidget {
  final String query;

  const SearchResultsScreen({super.key, required this.query});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  bool loading = true;
  List<Map<String, dynamic>> results = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final rows = await DbHelper.searchTransactions(widget.query);
    if (!mounted) return;
    setState(() {
      results = rows;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackTitle('SEARCH', onBack: () => Navigator.pop(context)),
              const SizedBox(height: 14),
              Text(
                loading
                    ? 'Searching for "${widget.query}"...'
                    : '${results.length} '
                          '${results.length == 1 ? 'result' : 'results'} '
                          'for "${widget.query}"',
                style: const TextStyle(color: formBlue, fontSize: 15),
              ),
              const SizedBox(height: 8),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 56, color: formHint),
                      SizedBox(height: 10),
                      Text(
                        'No results',
                        style: TextStyle(color: formHint, fontSize: 18),
                      ),
                    ],
                  ),
                )
              else
                for (final row in results) resultRow(row),
            ],
          ),
        ),
      ),
    );
  }

  Widget resultRow(Map<String, dynamic> row) {
    final date = row['date'] as String;
    final isTransfer = row['kind'] == 'transfer';
    final unpaid = row['status'] == 'unpaid';
    final details = [
      formatDate(date),
      if (row['account_name'] != null) row['account_name'] as String,
      if (isTransfer) 'Transfer',
      if (unpaid) 'Unpaid',
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFD8E3F4))),
      ),
      child: Row(
        children: [
          Icon(
            isTransfer
                ? Icons.swap_horiz
                : unpaid
                ? Icons.schedule
                : Icons.receipt_long_outlined,
            color: formBlue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row['title'] as String,
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  details,
                  style: const TextStyle(color: formHint, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            formatPeso((row['amount'] as num).toDouble()),
            style: const TextStyle(
              color: formBlue,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
