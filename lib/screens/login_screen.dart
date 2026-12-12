import 'package:flutter/material.dart';
import 'home_page.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  static const Color primaryBlue = Color(0xFF2055AC);
  static const Color darkBlue = Color(0xFF16458F);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // WHITE BACKGROUND
          const Positioned.fill(
            child: ColoredBox(
              color: Colors.white,
            ),
          ),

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
                            const Color(0xFF3E9FCB).withOpacity(0.78),
                            const Color(0xFF69CDE5).withOpacity(0.58),
                            const Color(0xFFA9E8F0).withOpacity(0.28),
                            Colors.white.withOpacity(0.0),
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
                            const Color(0xFF2055AC).withOpacity(0.78),
                            const Color(0xFF438FCB).withOpacity(0.55),
                            const Color(0xFF69CDE5).withOpacity(0.30),
                            Colors.white.withOpacity(0.0),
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
                            const Color(0xFF56C4DC).withOpacity(0.72),
                            const Color(0xFF75D5E5).withOpacity(0.48),
                            const Color(0xFFB7EAF0).withOpacity(0.25),
                            Colors.white.withOpacity(0.0),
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
                            const Color(0xFF69CDE5).withOpacity(0.08),
                            Colors.transparent,
                            Colors.transparent,
                            const Color(0xFF69CDE5).withOpacity(0.07),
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
                final horizontalPadding =
                    screenWidth < 360 ? 22.0 : 32.0;

                final topSpacing =
                    (screenHeight * 0.025).clamp(12.0, 25.0).toDouble();

                final logoHeight =
                    (screenHeight * 0.29).clamp(160.0, 254.0).toDouble();

                final logoBottomSpacing =
                    (screenHeight * 0.022).clamp(12.0, 20.0).toDouble();

                final fieldSpacing =
                    (screenHeight * 0.019).clamp(10.0, 17.0).toDouble();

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
                          minHeight: constraints.maxHeight -
                              topSpacing -
                              85,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // LOGO
                            SizedBox(
                              height: logoHeight,
                              width: double.infinity,
                              child: Image.asset(
                                'lib/assets/KaagaPay.png',
                                fit: BoxFit.contain,
                              ),
                            ),

                            SizedBox(height: logoBottomSpacing),

                            // USERNAME
                            TextField(
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                hintText: 'Username',
                                hintStyle: TextStyle(
                                  color: primaryBlue,
                                  fontSize: inputFontSize,
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 15,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: primaryBlue,
                                    width: 3,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: darkBlue,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: fieldSpacing),

                            // PASSWORD
                            TextField(
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle: TextStyle(
                                  color: primaryBlue,
                                  fontSize: inputFontSize,
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 15,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: primaryBlue,
                                    width: 3,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(35),
                                  borderSide: const BorderSide(
                                    color: darkBlue,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),

                            // FORGOT PASSWORD
                            Align(
                              alignment: Alignment.center,
                              child: TextButton(
                                onPressed: () {
                                  // Forgot password functionality.
                                },
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: primaryBlue,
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
                                  onPressed: () {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const HomePage(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: darkBlue,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(35),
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
                              Shadow(
                                color: primaryBlue,
                                blurRadius: 5,
                              ),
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
