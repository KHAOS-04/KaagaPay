import 'package:flutter/material.dart';

import '../utils/theme.dart';
import '../widgets/form_widgets.dart';

// ABOUT THE TEAM (Figma): the logo and one card per team member.
class AboutTeamScreen extends StatelessWidget {
  const AboutTeamScreen({super.key});

  static const List<({String name, String role})> team = [
    (
      name: 'Kia I. Soguilon',
      role: 'Leader, UI/UX Designer, Backend Developer',
    ),
    (name: 'Kaye C. Emperado', role: 'Frontend Developer'),
    (name: 'Jean Pearl Aurora C. Labrador', role: 'Frontend Developer'),
    (name: 'Jose Romel G. Mediavilla', role: 'Frontend Developer'),
    (name: 'Lyanne B. Jover', role: 'Frontend Developer'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BackTitle('ABOUT THE TEAM', onBack: () => Navigator.pop(context)),
              const SizedBox(height: 28),
              Center(
                child: TrueColors(
                  child: Image.asset(
                    'lib/assets/KaagaPay.png',
                    width: 142,
                    height: 142,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              for (final member in team)
                Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: formCardBlue,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: formBlue),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: const TextStyle(
                          color: formBlue,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        member.role,
                        style: const TextStyle(color: formBlue, fontSize: 14),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
