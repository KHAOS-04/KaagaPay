import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/category_style.dart';
import '../utils/date_filter.dart';
import '../utils/format.dart';
import 'analytics_widgets.dart';

// Analytics, EXPENSE view: paid expenses of the DateFilter period,
// one donut slice, legend dot and card per category, biggest first.
class AnalyticsExpScreen extends StatefulWidget {
  final VoidCallback? onUnpaidTap;

  const AnalyticsExpScreen({super.key, this.onUnpaidTap});

  @override
  State<AnalyticsExpScreen> createState() => _AnalyticsExpScreenState();
}

class _AnalyticsExpScreenState extends State<AnalyticsExpScreen> {
  bool loading = true;
  List<Map<String, dynamic>> categories = [];

  double get grandTotal =>
      categories.fold(0, (sum, c) => sum + (c['total'] as num).toDouble());

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final rows = await DbHelper.expenseByCategory(
      DateFilter.from,
      DateFilter.to,
    );
    if (!mounted) return;
    setState(() {
      categories = rows;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = grandTotal;
    final colors = [
      for (final c in categories) categoryColor(c['color'] as int?),
    ];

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
                          for (final c in categories)
                            (c['total'] as num).toDouble(),
                        ],
                        colors: colors,
                        size: 198,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                if (!loading && categories.isEmpty)
                  const AnalyticsNoData()
                else
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 5,
                      children: [
                        for (var i = 0; i < categories.length; i++)
                          AnalyticsLegendDot(
                            categories[i]['name'] as String,
                            colors[i],
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 17),
                Center(
                  child: AnalyticsSwitch(
                    unpaidSelected: false,
                    onExpenseTap: load, // already here: just refresh
                    onUnpaidTap: widget.onUnpaidTap ?? () {},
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
                  for (var i = 0; i < categories.length; i++)
                    AnalyticsItemCard(
                      title: (categories[i]['name'] as String).toUpperCase(),
                      amount: formatPeso(
                        (categories[i]['total'] as num).toDouble(),
                      ),
                      percent: percentText(
                        (categories[i]['total'] as num).toDouble(),
                        total,
                      ),
                      icon: categoryIcon(categories[i]['icon'] as String?),
                      iconColor: colors[i],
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
