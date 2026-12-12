import 'package:flutter/material.dart';

import '../screens/quick_access_screen.dart';

// The blue of every screen title and header line.
const Color headerBlue = Color(0xFF2055AC);

// The header of Home, Analytics, Wallet, Profile and Quick Access, laid out
// like the Figma design: the screen name on the left, the Quick Access
// arrow (52 x 52) on the right, and one blue line under both.
class ScreenHeader extends StatelessWidget {
  final String title;

  // Extra buttons between the title and the arrow (Home's calendar).
  final List<Widget> actions;

  // True only on Quick Access itself: the arrow points up, has a circle and
  // closes Quick Access.
  final bool quickAccessOpen;

  // Called after Quick Access closes again, so the screen can reload.
  final VoidCallback? onQuickAccessClosed;

  const ScreenHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.quickAccessOpen = false,
    this.onQuickAccessClosed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: const TextStyle(
                      color: headerBlue,
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              ...actions,
              const SizedBox(width: 4),
              quickAccessOpen
                  ? QuickAccessArrow(
                      open: true,
                      onTap: () => Navigator.pop(context),
                    )
                  : QuickAccessButton(onClosed: onQuickAccessClosed),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(height: 2, color: headerBlue),
      ],
    );
  }
}

// The arrow that opens Quick Access. While Quick Access is open it turns
// half a circle ("v" becomes "^") and gets a circle around it; when Quick
// Access closes it turns back.
class QuickAccessButton extends StatefulWidget {
  final VoidCallback? onClosed;

  const QuickAccessButton({super.key, this.onClosed});

  @override
  State<QuickAccessButton> createState() => _QuickAccessButtonState();
}

class _QuickAccessButtonState extends State<QuickAccessButton> {
  bool open = false;

  Future<void> openQuickAccess() async {
    if (open) return;
    setState(() => open = true);
    await QuickAccessScreen.open(context);
    if (!mounted) return;
    setState(() => open = false);
    widget.onClosed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return QuickAccessArrow(open: open, onTap: openQuickAccess);
  }
}

// The arrow itself: "v" when closed, "^" in a circle when open, animated.
class QuickAccessArrow extends StatelessWidget {
  final bool open;
  final VoidCallback onTap;

  static const Duration duration = Duration(milliseconds: 300);

  const QuickAccessArrow({super.key, required this.open, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: open ? 'Close Quick Access' : 'Open Quick Access',
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: AnimatedContainer(
          duration: duration,
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: open ? headerBlue : headerBlue.withValues(alpha: 0),
              width: 3,
            ),
          ),
          child: AnimatedRotation(
            turns: open ? 0.5 : 0,
            duration: duration,
            curve: Curves.easeInOut,
            child: const Icon(
              Icons.keyboard_arrow_down,
              color: headerBlue,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }
}
