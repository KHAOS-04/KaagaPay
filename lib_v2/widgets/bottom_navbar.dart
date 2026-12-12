import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback onAddPressed;

  // True while the + menu is open: the menu draws its own moving +/X,
  // so the real + is hidden to stop it peeking out behind the X.
  final bool hidePlus;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAddPressed,
    this.hidePlus = false,
  });

  static const Color primaryBlue = Color(0xFF2055AC);

  // Marks the + button so the + menu can find where it is on the screen
  // and draw its moving +/X button exactly on top of it.
  static final GlobalKey plusKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 85,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            // Horizontal Blue Line
            Positioned(
              top: 7,
              left: 15,
              right: 15,
              child: Container(height: 2, color: primaryBlue),
            ),

            // Navigation Items
            Positioned(
              top: 15,
              left: 0,
              right: 0,
              child: Row(
                children: [
                  // HOME
                  Expanded(
                    child: navigationItem(
                      icon: Icons.home_outlined,
                      label: 'HOME',
                      index: 0,
                    ),
                  ),

                  // ANALYTICS
                  Expanded(
                    child: navigationItem(
                      icon: Icons.pie_chart_outline,
                      label: 'ANALYTICS',
                      index: 1,
                    ),
                  ),

                  // CENTER SPACE
                  const Expanded(child: SizedBox()),

                  // WALLET
                  Expanded(
                    child: navigationItem(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'WALLET',
                      index: 2,
                    ),
                  ),

                  // PROFILE
                  Expanded(
                    child: navigationItem(
                      icon: Icons.person_outline,
                      label: 'PROFILE',
                      index: 3,
                    ),
                  ),
                ],
              ),
            ),

            // CENTER PLUS BUTTON
            Positioned(
              top: -29,
              child: GestureDetector(
                onTap: onAddPressed,
                child: Opacity(
                  opacity: hidePlus ? 0 : 1,
                  child: PlusCircle(key: plusKey),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // REUSABLE NAVIGATION ITEM
  Widget navigationItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    bool isSelected = currentIndex == index;

    return GestureDetector(
      onTap: () {
        onTap(index);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon Container
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected ? primaryBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 29,
              color: isSelected ? Colors.white : primaryBlue,
            ),
          ),

          const SizedBox(height: 3),

          // Navigation Label
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              color: primaryBlue,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// The round + button. The + menu shows the same widget turned 45 degrees,
// which makes the + look like an X.
class PlusCircle extends StatelessWidget {
  const PlusCircle({super.key});

  static const double size = 76;
  static const Color primaryBlue = Color(0xFF2055AC);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,

      // White Circular Surrounding Padding
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),

      padding: const EdgeInsets.all(6),

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: primaryBlue, width: 4),
        ),
        child: const Icon(Icons.add, color: primaryBlue, size: 43),
      ),
    );
  }
}
