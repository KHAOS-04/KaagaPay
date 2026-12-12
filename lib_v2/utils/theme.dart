import 'package:flutter/material.dart';

import 'prefs.dart';

// Light or dark, for the whole app. Saved with shared_preferences and loaded
// in main(); the Dark Mode tile in Quick Access calls toggleDarkMode().
final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

bool get isDarkMode => themeMode.value == ThemeMode.dark;

Future<void> toggleDarkMode() async {
  final dark = !isDarkMode;
  themeMode.value = dark ? ThemeMode.dark : ThemeMode.light;
  await AppPrefs.setDarkMode(dark);
}

// Every screen was drawn with fixed light colours (like the Figma), so a
// dark ThemeData alone would change almost nothing. Dark mode therefore
// flips the colours of the whole app: every channel is inverted and red and
// blue swap places. White turns black and the blues stay blue, only lighter.
//
// Flipping twice gives back the exact colour, so a part that must keep its
// real colour (category colours, the pie chart, the logo) is simply flipped
// once more: see TrueColors and trueColor below.
const ColorFilter darkModeFilter = ColorFilter.matrix([
  0, 0, -1, 0, 255, // red   = 255 - blue
  0, -1, 0, 0, 255, // green = 255 - green
  -1, 0, 0, 0, 255, // blue  = 255 - red
  0, 0, 0, 1, 0, //    alpha stays
]);

Color _flip(Color c) {
  final argb = c.toARGB32();
  final r = (argb >> 16) & 0xFF;
  final g = (argb >> 8) & 0xFF;
  final b = argb & 0xFF;
  return Color.fromARGB((argb >> 24) & 0xFF, 255 - b, 255 - g, 255 - r);
}

// The colour to paint so that, after the dark mode flip, the screen shows
// exactly [color]. In light mode it is [color] itself.
Color trueColor(Color color) => isDarkMode ? _flip(color) : color;

// Shows [child] in its real colours in both modes (it is flipped back in
// dark mode). Use it only around small coloured parts, e.g. a category icon
// or the pie chart, not around white backgrounds.
class TrueColors extends StatelessWidget {
  final Widget child;

  const TrueColors({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, child) {
        if (mode != ThemeMode.dark) return child!;
        return ColorFiltered(colorFilter: darkModeFilter, child: child);
      },
      child: child,
    );
  }
}
