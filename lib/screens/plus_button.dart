import 'package:flutter/material.dart';

const Color kBlue = Color(0xFF1A4FA3);
const Color kPanel = Color(0xFFDCE4F3);

class QuickActionsScreen extends StatelessWidget {
  const QuickActionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 
      body: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            height: 300,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Add Planned Payments (top center)
                const Positioned(
                  top: 20,
                  child: _ActionItem(
                    icon: Icons.more_time,
                    label: 'Add Planned\nPayments',
                  ),
                ),
                // Add Expenses (left)
                const Positioned(
                  left: 40,
                  top: 102,
                  child: _ActionItem(
                    icon: Icons.ios_share,
                    label: 'Add\nExpenses',
                  ),
                ),
                // Account Transfer (right)
                const Positioned(
                  right: 40,
                  top: 102,
                  child: _ActionItem(
                    icon: Icons.swap_horiz,
                    label: 'Account\nTransfer',
                  ),
                ),
                // Close button (Updated with GestureDetector to pop the screen)
                Positioned(
                  bottom: 20,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(color: kBlue, width: 5),
                      ),
                      child: const Icon(Icons.close, color: kBlue, size: 34),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ActionItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
    );
  }
}