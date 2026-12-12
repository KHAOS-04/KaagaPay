import 'package:flutter/material.dart';

import '../main.dart';
import '../db/db_helper.dart';
import '../utils/messages.dart';
import '../utils/session.dart';

const Color _primaryBlue = Color(0xFF2055AC);
const Color _darkBlue = Color(0xFF16458F);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  // True while the database is being checked, so Login cannot be pressed twice.
  bool loggingIn = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (loggingIn) return;

    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      showError(context, 'Enter your username and password');
      return;
    }

    setState(() => loggingIn = true);
    final user = await DbHelper.login(username, password);
    if (!mounted) return;
    setState(() => loggingIn = false);

    if (user == null) {
      showError(context, 'Wrong username or password');
      return;
    }

    Session.user = user;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => MainScreen()),
    );
  }

  void openForgotPassword() {
    showDialog(
      context: context,
      builder: (context) => const _ForgotPasswordDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // WHITE BACKGROUND
          const Positioned.fill(child: ColoredBox(color: Colors.white)),

          // BACKGROUND GRADIENTS
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  // UPPER-LEFT BLUE / CYAN GLOW
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-1.05, -1.15),
                          radius: 1.25,
                          colors: [
                            const Color(0xFF3E9FCB).withValues(alpha: 0.78),
                            const Color(0xFF69CDE5).withValues(alpha: 0.58),
                            const Color(0xFFA9E8F0).withValues(alpha: 0.28),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.34, 0.68, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // LOWER-LEFT BLUE / CYAN GLOW
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-1.12, 1.18),
                          radius: 1.18,
                          colors: [
                            const Color(0xFF2055AC).withValues(alpha: 0.78),
                            const Color(0xFF438FCB).withValues(alpha: 0.55),
                            const Color(0xFF69CDE5).withValues(alpha: 0.30),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.36, 0.70, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // LOWER-RIGHT CYAN / BLUE GLOW
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(1.12, 1.18),
                          radius: 1.22,
                          colors: [
                            const Color(0xFF56C4DC).withValues(alpha: 0.72),
                            const Color(0xFF75D5E5).withValues(alpha: 0.48),
                            const Color(0xFFB7EAF0).withValues(alpha: 0.25),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.36, 0.70, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // SUBTLE COOL TINT
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF69CDE5).withValues(alpha: 0.08),
                            Colors.transparent,
                            Colors.transparent,
                            const Color(0xFF69CDE5).withValues(alpha: 0.07),
                          ],
                          stops: const [0.0, 0.28, 0.70, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // RESPONSIVE LOGIN CONTENT
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;
                final screenHeight = constraints.maxHeight;

                // Adjust spacing and sizes based on the available screen.
                final horizontalPadding = screenWidth < 360 ? 22.0 : 32.0;

                final topSpacing = (screenHeight * 0.025)
                    .clamp(12.0, 25.0)
                    .toDouble();

                final logoHeight = (screenHeight * 0.29)
                    .clamp(160.0, 254.0)
                    .toDouble();

                final logoBottomSpacing = (screenHeight * 0.022)
                    .clamp(12.0, 20.0)
                    .toDouble();

                final fieldSpacing = (screenHeight * 0.019)
                    .clamp(10.0, 17.0)
                    .toDouble();

                final inputFontSize = screenWidth < 360 ? 16.0 : 18.0;

                return Stack(
                  children: [
                    // Scroll when the available screen height is small.
                    SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        topSpacing,
                        horizontalPadding,
                        85,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - topSpacing - 85,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // LOGO
                            SizedBox(
                              height: logoHeight,
                              width: double.infinity,
                              child: TrueColors(
                                child: Image.asset(
                                  'lib/assets/KaagaPay.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),

                            SizedBox(height: logoBottomSpacing),

                            // USERNAME
                            TextField(
                              controller: usernameController,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: 'Username',
                                hintStyle: TextStyle(
                                  color: _primaryBlue,
                                  fontSize: inputFontSize,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 15,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: _primaryBlue,
                                    width: 3,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: _darkBlue,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: fieldSpacing),

                            // PASSWORD (obscureText hides what is typed)
                            TextField(
                              controller: passwordController,
                              obscureText: true,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => login(),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle: TextStyle(
                                  color: _primaryBlue,
                                  fontSize: inputFontSize,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 15,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: _primaryBlue,
                                    width: 3,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: _darkBlue,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),

                            // FORGOT PASSWORD
                            Align(
                              alignment: Alignment.center,
                              child: TextButton(
                                onPressed: openForgotPassword,
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: _primaryBlue,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: fieldSpacing),

                            // LOGIN BUTTON
                            Center(
                              child: SizedBox(
                                width: 165,
                                height: 47,
                                child: ElevatedButton(
                                  onPressed: login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _darkBlue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(35),
                                    ),
                                  ),
                                  child: const Text(
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // KEEP THE TAGLINE NEAR THE BOTTOM ON ALL SCREEN SIZES.
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 10,
                      child: IgnorePointer(
                        child: Text(
                          'The Smarter Way to Send Love Home.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: screenWidth < 360 ? 13 : 16,
                            fontWeight: FontWeight.w500,
                            shadows: const [
                              Shadow(color: _primaryBlue, blurRadius: 5),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// "Forgot Password?" dialog. It is a StatefulWidget so it can own (and
// dispose) its three text controllers.
class _ForgotPasswordDialog extends StatefulWidget {
  const _ForgotPasswordDialog();

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  final usernameController = TextEditingController();
  final pinController = TextEditingController();
  final newPasswordController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    pinController.dispose();
    newPasswordController.dispose();
    super.dispose();
  }

  Future<void> reset() async {
    final username = usernameController.text.trim();
    final pin = pinController.text.trim();
    final newPassword = newPasswordController.text;

    if (username.isEmpty || pin.isEmpty || newPassword.isEmpty) {
      showError(context, 'Fill in username, PIN and new password');
      return;
    }

    final changed = await DbHelper.resetPassword(username, pin, newPassword);
    if (!mounted) return;

    if (!changed) {
      showError(context, 'Wrong username or PIN');
      return;
    }

    Navigator.pop(context);
    showSuccess(context, 'Password changed. You can log in now.');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Reset Password',
        style: TextStyle(color: _primaryBlue, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextField(
              controller: pinController,
              decoration: const InputDecoration(labelText: 'PIN'),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
            ),
            TextField(
              controller: newPasswordController,
              decoration: const InputDecoration(labelText: 'New password'),
              obscureText: true,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: reset,
          style: ElevatedButton.styleFrom(
            backgroundColor: _darkBlue,
            foregroundColor: Colors.white,
          ),
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
