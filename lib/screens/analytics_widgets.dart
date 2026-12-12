import 'package:flutter/material.dart';
import 'quick_access_screen.dart';

const Color kaagaBlue = Color(0xFF2055AC);
const Color kaagaCard = Color(0xFFDCE5F3);
const Color kaagaText = Color(0xFF2055AC);

class AnalyticsHeader extends StatelessWidget {
  const AnalyticsHeader({super.key});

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
                  color: kaagaBlue,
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
                border: Border.all(color: kaagaBlue, width: 3),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.keyboard_arrow_down,
                    color: kaagaBlue, size: 30),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuickAccessScreen(
                        onProfileTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Container(height: 2, color: kaagaBlue),
      ],
    );
  }
}

class AnalyticsDonutChart extends StatelessWidget {
  final List<double> values;
  final List<Color> colors;
  final double size;

  const AnalyticsDonutChart({
    super.key,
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
    final rect = Offset.zero & size;
    final total = values.fold<double>(0, (a, b) => a + b);
    double start = -1.57079632679;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.22
      ..strokeCap = StrokeCap.butt;

    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * 6.28318530718;
      paint.color = colors[i];
      canvas.drawArc(
        rect.deflate(paint.strokeWidth / 2),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class AnalyticsSwitch extends StatelessWidget {
  final bool unpaidSelected;
  final VoidCallback onExpenseTap;
  final VoidCallback onUnpaidTap;

  const AnalyticsSwitch({
    super.key,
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
        border: Border.all(color: kaagaBlue, width: 1),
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
                  color: unpaidSelected ? Colors.white : kaagaBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text('EXPENSE',
                    style: TextStyle(
                      color: unpaidSelected ? kaagaBlue : Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    )),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onUnpaidTap,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: unpaidSelected ? kaagaBlue : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text('UNPAID',
                    style: TextStyle(
                      color: unpaidSelected ? Colors.white : kaagaBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    )),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AnalyticsItemCard extends StatelessWidget {
  final String title;
  final String amount;
  final String percent;
  final IconData icon;
  final Color iconColor;

  const AnalyticsItemCard({
    super.key,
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
        color: kaagaCard,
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
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: kaagaBlue,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                Text(amount,
                    style: const TextStyle(
                        color: kaagaBlue,
                        fontSize: 23,
                        height: 1.2,
                        fontWeight: FontWeight.w400)),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(percent,
              style: const TextStyle(
                  color: kaagaBlue,
                  fontSize: 25,
                  fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }
}
