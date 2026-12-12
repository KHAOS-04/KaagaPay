import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/bottom_navbar.dart';

const Color kBlue = Color(0xFF1A4FA3);
const Color kPanel = Color(0xFFDCE4F3);

// The + menu. It is opened by MainScreen with showGeneralDialog.
//
// The round + button turns into the X button: a copy of the + is drawn
// exactly on top of the real one (plusRect), then it turns 45 degrees
// (so the + looks like an X) and moves down a little. When the menu
// closes, the animation runs backwards and it becomes the + again.
class QuickActionsScreen extends StatelessWidget {
  // The dialog's open/close animation (0 = closed, 1 = open).
  final Animation<double> animation;

  // Where the real + button is on the screen. Null if it was not found.
  final Rect? plusRect;

  const QuickActionsScreen({
    super.key,
    this.animation = kAlwaysCompleteAnimation,
    this.plusRect,
  });

  // Bubble results: MainScreen opens the matching screen after the menu closes.
  static const String addExpense = 'expense';
  static const String addPlannedPayment = 'planned';
  static const String accountTransfer = 'transfer';

  // How far the X sits below the + (the old X button position).
  static const double _xBottomMargin = 20;
  static const double _xSize = 62;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context);

    // Where the X goes: centred, a little above the bottom edge.
    final xCenter = Offset(
      screen.size.width / 2,
      screen.size.height - screen.padding.bottom - _xBottomMargin - _xSize / 2,
    );

    // Where the + starts. If it was not found, start just above the X.
    final startRect =
        plusRect ??
        Rect.fromCenter(
          center: xCenter - const Offset(0, 25),
          width: PlusCircle.size,
          height: PlusCircle.size,
        );
    final moveDown = xCenter.dy - startRect.center.dy;

    // Smooth movement, with a small bounce when it opens.
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );

    return Scaffold(
      // Transparent so the screen behind shows through the gradient.
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // White background: solid white at the bottom, fading to clear
          // 80% of the way up, so the blue labels are easy to read.
          // It fades in and out together with the menu.
          Positioned.fill(
            child: FadeTransition(
              opacity: animation,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.white, Colors.white.withValues(alpha: 0)],
                    stops: const [0, 0.8],
                  ),
                ),
              ),
            ),
          ),

          // The three bubbles fade in and out.
          FadeTransition(
            opacity: animation,
            child: SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Add Planned Payments (top center)
                      Positioned(
                        top: 20,
                        child: _ActionItem(
                          icon: Icons.more_time,
                          label: 'Add Planned\nPayments',
                          onTap: () =>
                              Navigator.pop(context, addPlannedPayment),
                        ),
                      ),
                      // Add Expenses (left)
                      Positioned(
                        left: 40,
                        top: 102,
                        child: _ActionItem(
                          icon: Icons.ios_share,
                          label: 'Add\nExpenses',
                          onTap: () => Navigator.pop(context, addExpense),
                        ),
                      ),
                      // Account Transfer (right)
                      Positioned(
                        right: 40,
                        top: 102,
                        child: _ActionItem(
                          icon: Icons.swap_horiz,
                          label: 'Account\nTransfer',
                          onTap: () => Navigator.pop(context, accountTransfer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // The + that turns into the X. Tapping it closes the menu.
          Positioned.fromRect(
            rect: startRect,
            child: AnimatedBuilder(
              animation: curved,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, moveDown * curved.value),
                  child: Transform.rotate(
                    angle: curved.value * math.pi / 4, // 45 degrees
                    child: child,
                  ),
                );
              },
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Semantics(
                  label: 'Close',
                  button: true,
                  child: const PlusCircle(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 130,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: kPanel,
              ),
              child: Icon(icon, color: kBlue, size: 36),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: kBlue,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
