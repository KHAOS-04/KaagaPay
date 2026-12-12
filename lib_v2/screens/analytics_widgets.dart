import 'package:flutter/material.dart';

import '../utils/date_filter.dart';
import '../utils/theme.dart';
import '../widgets/screen_header.dart';
import 'analytics_screen.dart';

// Widgets shared by the Expense and the Unpaid analytics views.

const Color kaagaBlue = Color(0xFF2055AC);
const Color kaagaCard = Color(0xFFDCE5F3);
const Color kaagaText = Color(0xFF2055AC);
const Color kaagaEmptyRing = Color(0xFFE0E0E0); // donut with no data

// "57.7%": part / total * 100 with one decimal (0.0% when total is 0).
String percentText(double part, double total) {
  if (total <= 0) return '0.0%';
  return '${(part / total * 100).toStringAsFixed(1)}%';
}

// "ANALYTICS" with the Quick Access button, a line, and the DateFilter
// period (for example "DECEMBER 2026") under it.
class AnalyticsHeader extends StatelessWidget {
  final String? periodLabel; // null = DateFilter.label

  const AnalyticsHeader({super.key, this.periodLabel});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // The same header as every main screen (see ScreenHeader).
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5),
          child: ScreenHeader(
            title: 'ANALYTICS',
            onQuickAccessClosed: AnalyticsScreen.reload,
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            periodLabel ?? DateFilter.label,
            style: const TextStyle(
              color: kaagaBlue,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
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
      // TrueColors: the slices keep their category colours in dark mode.
      child: TrueColors(
        child: CustomPaint(
          painter: _DonutPainter(values: values, colors: colors),
        ),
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
    final ring = rect.deflate(paint.strokeWidth / 2);

    // No data: an empty grey ring.
    if (total <= 0 || values.length != colors.length) {
      paint.color = kaagaEmptyRing;
      canvas.drawArc(ring, 0, 6.28318530718, false, paint);
      return;
    }

    for (int i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = (values[i] / total) * 6.28318530718;
      paint.color = colors[i];
      canvas.drawArc(ring, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

// EXPENSE / UNPAID pill. The blue pill slides over to the side that was
// tapped. Each Analytics view builds its own switch, so the switch remembers
// where the pill was last shown and slides from there.
class AnalyticsSwitch extends StatefulWidget {
  final bool unpaidSelected;
  final VoidCallback onExpenseTap;
  final VoidCallback onUnpaidTap;

  const AnalyticsSwitch({
    super.key,
    required this.unpaidSelected,
    required this.onExpenseTap,
    required this.onUnpaidTap,
  });

  static const Duration slideDuration = Duration(milliseconds: 280);

  // Where the pill was last shown (false = EXPENSE).
  static bool _lastUnpaid = false;

  @override
  State<AnalyticsSwitch> createState() => _AnalyticsSwitchState();
}

class _AnalyticsSwitchState extends State<AnalyticsSwitch> {
  // Where the pill is drawn now; it starts at the old side and then moves.
  late bool pillOnUnpaid;

  @override
  void initState() {
    super.initState();
    pillOnUnpaid = AnalyticsSwitch._lastUnpaid; // read before it changes
    AnalyticsSwitch._lastUnpaid = widget.unpaidSelected;
    if (pillOnUnpaid != widget.unpaidSelected) {
      // Next frame: move to the selected side, so the pill slides.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => pillOnUnpaid = widget.unpaidSelected);
      });
    }
  }

  @override
  void didUpdateWidget(AnalyticsSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    AnalyticsSwitch._lastUnpaid = widget.unpaidSelected;
    pillOnUnpaid = widget.unpaidSelected;
  }

  Widget label(String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AnalyticsSwitch.slideDuration,
            // merge: keep the app's font, change only these
            style: DefaultTextStyle.of(context).style.merge(
              TextStyle(
                color: active ? Colors.white : kaagaBlue,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            child: Text(text),
          ),
        ),
      ),
    );
  }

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
      child: Stack(
        children: [
          // the sliding blue pill (half the width)
          AnimatedAlign(
            duration: AnalyticsSwitch.slideDuration,
            curve: Curves.easeInOut,
            alignment: pillOnUnpaid
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: kaagaBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          Row(
            children: [
              label('EXPENSE', !pillOnUnpaid, widget.onExpenseTap),
              label('UNPAID', pillOnUnpaid, widget.onUnpaidTap),
            ],
          ),
        ],
      ),
    );
  }
}

// A coloured dot with a name, under the donut.
class AnalyticsLegendDot extends StatelessWidget {
  final String label;
  final Color color;
  final double dotSize;

  const AnalyticsLegendDot(
    this.label,
    this.color, {
    super.key,
    this.dotSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrueColors(
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF666666), fontSize: 11),
        ),
      ],
    );
  }
}

// Shown under the empty grey ring.
class AnalyticsNoData extends StatelessWidget {
  const AnalyticsNoData({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No data for this period',
        style: TextStyle(color: Color(0xFF8E8E93), fontSize: 15),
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
  final VoidCallback? onTap; // null = the card does nothing when tapped

  const AnalyticsItemCard({
    super.key,
    required this.title,
    required this.amount,
    required this.percent,
    required this.icon,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: _card());
  }

  Widget _card() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: kaagaCard,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          TrueColors(
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 23),
            ),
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
                    color: kaagaBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  amount,
                  style: const TextStyle(
                    color: kaagaBlue,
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
              color: kaagaBlue,
              fontSize: 25,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
