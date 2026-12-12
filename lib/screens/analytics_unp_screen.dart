import 'package:flutter/material.dart';
import 'quick_access_screen.dart';

class AnalyticsUnpScreen extends StatelessWidget {
  final VoidCallback? onExpenseTap;

  const AnalyticsUnpScreen({super.key, this.onExpenseTap});

  @override
  Widget build(BuildContext context) {
    // Colors used for the unpaid bills chart.
    const rent = Color(0xFFFFE6A0);
    const electric = Color(0xFFFF985A);
    const water = Color(0xFF8ABFE8);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _AnalyticsHeader(),
            const SizedBox(height: 4),
            const Text(
              '₱ 15,250',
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
                    values: const [73.8, 21.2, 4.9],
                    colors: const [rent, electric, water],
                    size: 198,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: 18,
              runSpacing: 8,
              children: [
                _UnpaidLegend('Monthly Rent', rent),
                _UnpaidLegend('Electric Bills', electric),
                _UnpaidLegend('Water Bills', water),
              ],
            ),
            const SizedBox(height: 38),
            Center(
              child: _AnalyticsSwitch(
                unpaidSelected: true,
                onExpenseTap: onExpenseTap ?? () {},
                onUnpaidTap: () {},
              ),
            ),
            const SizedBox(height: 14),
            const _AnalyticsItemCard(
              title: 'Monthly Rent',
              amount: '₱ 12,000.00',
              percent: '73.8%',
              icon: Icons.home_outlined,
              iconColor: Color(0xFFFFD978),
            ),
            const _AnalyticsItemCard(
              title: 'Electricity Bill',
              amount: '₱ 3,450.00',
              percent: '21.2%',
              icon: Icons.electric_bolt_outlined,
              iconColor: electric,
            ),
            const _AnalyticsItemCard(
              title: 'Water Bill',
              amount: '₱ 800.00',
              percent: '4.9%',
              icon: Icons.water_drop_outlined,
              iconColor: water,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnpaidLegend extends StatelessWidget {
  final String text;
  final Color color;

  const _UnpaidLegend(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          text,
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
