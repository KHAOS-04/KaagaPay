import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/messages.dart';
import '../utils/prefs.dart';
import '../utils/session.dart';

// PIN check before showing an account or making a transfer.
// Gives back true (Navigator.pop(context, true)) when the PIN of the
// logged-in user is right. Going back without a right PIN gives null.
class Verification extends StatefulWidget {
  const Verification({super.key});

  static const int pinLength = 6;

  // Opens the PIN screen and gives back true only if the PIN was right.
  static Future<bool> ask(BuildContext context) async {
    final verified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const Verification()),
    );
    return verified == true;
  }

  @override
  State<Verification> createState() => _VerificationState();
}

class _VerificationState extends State<Verification> {
  static const Color blue = Color(0xFF2055A5);

  // The digits typed so far (at most 6).
  String pin = '';
  bool checking = false;

  void addDigit(String digit) {
    if (pin.length >= Verification.pinLength) return;
    setState(() => pin += digit);
  }

  void removeDigit() {
    if (pin.isEmpty) return;
    setState(() => pin = pin.substring(0, pin.length - 1));
  }

  // SIMULATED fingerprint for the prototype demo: no sensor is read, a tap
  // on the fingerprint key always counts as the right finger, unless it was
  // turned off in Settings.
  Future<void> fingerprint() async {
    if (checking) return;
    final off = await AppPrefs.getFingerprintOff();
    if (!mounted) return;
    if (off) {
      showError(context, 'Fingerprint is turned off. Enter your PIN.');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context, true);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Fingerprint recognized'),
        backgroundColor: Colors.green.shade700,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> enter() async {
    if (checking) return;
    if (pin.length < Verification.pinLength) {
      showError(context, 'Enter your 6-digit PIN');
      return;
    }

    final user = Session.user;
    if (user == null) {
      showError(context, 'Please log in again');
      return;
    }

    checking = true;
    final right = await DbHelper.checkPin(user['id'] as int, pin);
    checking = false;
    if (!mounted) return;

    if (right) {
      Navigator.pop(context, true);
    } else {
      showError(context, 'Wrong PIN');
      setState(() => pin = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text(
                'Verification',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: blue,
                ),
              ),
              Container(
                height: 2,
                color: blue,
                margin: const EdgeInsets.only(top: 5),
              ),
              const SizedBox(height: 20),
              const Icon(Icons.lock_outline, size: 65, color: blue),
              const SizedBox(height: 5),
              const Text(
                'Enter Pin',
                style: TextStyle(fontSize: 16, color: blue),
              ),
              const SizedBox(height: 12),

              // The 6 PIN boxes. A typed digit shows as a dot.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < Verification.pinLength; i++)
                    pinBox(filled: i < pin.length),
                ],
              ),
              const SizedBox(height: 34),
              keyRow([digitKey('1'), digitKey('2'), digitKey('3')]),
              const SizedBox(height: 16),
              keyRow([digitKey('4'), digitKey('5'), digitKey('6')]),
              const SizedBox(height: 16),
              keyRow([digitKey('7'), digitKey('8'), digitKey('9')]),
              const SizedBox(height: 16),
              keyRow([
                iconKey(Icons.fingerprint, 'Fingerprint', fingerprint),
                digitKey('0'),
                iconKey(Icons.backspace_outlined, 'Backspace', removeDigit),
              ]),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      // ENTER sits in bottomNavigationBar, so the "Wrong PIN" SnackBar
      // appears above it instead of covering it.
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(36, 14, 36, 30),
          child: Align(heightFactor: 1, child: enterButton()),
        ),
      ),
    );
  }

  Widget enterButton() {
    return GestureDetector(
      onTap: enter,
      child: Container(
        width: 253,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: blue,
          borderRadius: BorderRadius.circular(11),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 7,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Text(
          'ENTER',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }

  Widget pinBox({required bool filled}) {
    return Container(
      width: 45,
      height: 45,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3FA),
        border: Border.all(color: blue),
        borderRadius: BorderRadius.circular(16),
      ),
      child: filled
          ? Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                color: blue,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }

  Widget keyRow(List<Widget> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: keys,
    );
  }

  Widget digitKey(String digit) {
    return GestureDetector(
      onTap: () => addDigit(digit),
      child: Container(
        width: 100,
        height: 88,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: blue),
          borderRadius: BorderRadius.circular(17),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Text(digit, style: const TextStyle(fontSize: 25, color: blue)),
      ),
    );
  }

  Widget iconKey(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 100,
        height: 88,
        alignment: Alignment.center,
        child: Icon(icon, size: 45, color: blue, semanticLabel: label),
      ),
    );
  }
}
