import 'package:flutter/material.dart';
import 'quick_access_screen.dart';

class AnalyticsExpScreen extends StatelessWidget {
  final VoidCallback? onUnpaidTap;

  const AnalyticsExpScreen({super.key, this.onUnpaidTap});

  static const List<Color> _colors = [
    Color(0xFF2055AC),
    Color(0xFF9BD487),
    Color(0xFFFFD84A),
    Color(0xFF9B3DC4),
    Color(0xFFB51B22),
    Color(0xFFF58ABC),
    Color(0xFFFFA83F),
    Color(0xFFB4E7FA),
  ];

  @override
  Widget build(BuildContext context) {
    // Expense categories and their displayed values.
    final items = [
      const _ExpenseData('VACATION', '₱ 67,500.00', '65.6%',
          Icons.map_outlined, Color(0xFF9EDCF2)),
      const _ExpenseData('PET', '₱ 21,300.00', '17.5%',
          Icons.pets, Color(0xFFFFD32A)),
      const _ExpenseData('FOODS AND DRINKS', '₱ 12,500.00', '10.3%',
          Icons.local_drink_outlined, Color(0xFFFFA83F)),
      const _ExpenseData('EDUCATION', '₱ 8,900.00', '7.0%',
          Icons.school_outlined, _kaagaBlue),
      const _ExpenseData('SOCIAL LIFE', '₱ 4,500.00', '3.6%',
          Icons.people_outline, Color(0xFFF58ABC)),
      const _ExpenseData('SHOPPING', '₱ 4,100.00', '3.2%',
          Icons.shopping_bag_outlined, Color(0xFFB51B22)),
      const _ExpenseData('ENTERTAINMENT', '₱ 3,000.00', '2.4%',
          Icons.celebration_outlined, Color(0xFF9BD487)),
      const _ExpenseData('TRANSPORT', '₱ 500.00', '0.4%',
          Icons.directions_bus_outlined, Color(0xFF9B3DC4)),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _AnalyticsHeader(),
            const SizedBox(height: 4),
            const Text(
              '₱ 127,175',
              style: TextStyle(
                color: _kaagaBlue,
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
                  child: _AnalyticsDonutChart(
                    values: const [7.0, 2.4, 17.5, 0.4, 3.2, 3.6, 10.3, 65.6],
                    colors: _colors,
                    size: 198,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 3),
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 5,
              children: [
                _LegendDot('Transport', Color(0xFF9B3DC4)),
                _LegendDot('Shopping', Color(0xFFB51B22)),
                _LegendDot('Social life', Color(0xFFF58ABC)),
                _LegendDot('Foods & Drinks', Color(0xFFFFA83F)),
                _LegendDot('Vacation', Color(0xFFB4E7FA)),
                _LegendDot('Education', Color(0xFF2055AC)),
                _LegendDot('Entertainment', Color(0xFF9BD487)),
                _LegendDot('Pet', Color(0xFFFFD84A)),
              ],
            ),
            const SizedBox(height: 17),
            Center(
              child: _AnalyticsSwitch(
                unpaidSelected: false,
                onExpenseTap: () {},
                onUnpaidTap: onUnpaidTap ?? () {},
              ),
            ),
            const SizedBox(height: 14),
            ...items.map(
              (item) => _AnalyticsItemCard(
                title: item.title,
                amount: item.amount,
                percent: item.percent,
                icon: item.icon,
                iconColor: item.iconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseData {
  final String title;
  final String amount;
  final String percent;
  final IconData icon;
  final Color iconColor;

  const _ExpenseData(
    this.title,
    this.amount,
    this.percent,
    this.icon,
    this.iconColor,
  );
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF666666),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

const Color _kaagaBlue = Color(0xFF2055AC);
const Color _kaagaCard = Color(0xFFDCE5F3);

class _AnalyticsHeader extends StatelessWidget {
  const _AnalyticsHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'ANALYTICS',
                style: TextStyle(
                  color: _kaagaBlue,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _kaagaBlue, width: 3),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: _kaagaBlue,
                  size: 30,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuickAccessScreen(
                        onProfileTap: () => Navigator.pop(context),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Container(height: 2, color: _kaagaBlue),
      ],
    );
  }
}

class _AnalyticsDonutChart extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final double size;

  const _AnalyticsDonutChart({
    required this.values,
    required this.colors,
    this.size = 198,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(values: values, colors: colors),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _DonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || values.length != colors.length) return;

    final total = values.fold<double>(0, (sum, value) => sum + value);
    if (total <= 0) return;

    final rect = Offset.zero & size;
    var startAngle = -1.57079632679;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.22
      ..strokeCap = StrokeCap.butt;

    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;

      final sweepAngle = (values[i] / total) * 6.28318530718;
      paint.color = colors[i];

      canvas.drawArc(
        rect.deflate(paint.strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}

class _AnalyticsSwitch extends StatelessWidget {
  final bool unpaidSelected;
  final VoidCallback onExpenseTap;
  final VoidCallback onUnpaidTap;

  const _AnalyticsSwitch({
    required this.unpaidSelected,
    required this.onExpenseTap,
    required this.onUnpaidTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: 218,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(color: _kaagaBlue),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onExpenseTap,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unpaidSelected ? Colors.white : _kaagaBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'EXPENSE',
                  style: TextStyle(
                    color: unpaidSelected ? _kaagaBlue : Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onUnpaidTap,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unpaidSelected ? _kaagaBlue : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'UNPAID',
                  style: TextStyle(
                    color: unpaidSelected ? Colors.white : _kaagaBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsItemCard extends StatelessWidget {
  final String title;
  final String amount;
  final String percent;
  final IconData icon;
  final Color iconColor;

  const _AnalyticsItemCard({
    required this.title,
    required this.amount,
    required this.percent,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: _kaagaCard,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 23),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _kaagaBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  amount,
                  style: const TextStyle(
                    color: _kaagaBlue,
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            percent,
            style: const TextStyle(
              color: _kaagaBlue,
              fontSize: 25,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
