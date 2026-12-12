import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ChooseMonthScreen(),
    ),
  );
}


const Color kBlue = Color(0xFF1A4FA3);
const Color kPanel = Color(0xFFDCE4F3);
const Color kFaded = Color(0xFF8DA8D3);

class ChooseMonthScreen extends StatelessWidget {
  const ChooseMonthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        margin: const EdgeInsets.only(top: 50),
        decoration: const BoxDecoration(
          color: kPanel,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              const SizedBox(height: 32),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Choose Month',
                  style: TextStyle(
                    color: kBlue,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Month chips (clipped at both edges like the design)
              SizedBox(
                height: 62,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    maxWidth: 600,
                    child: Transform.translate(
                      offset: const Offset(-30, 0),
                      child: const Row(
                        children: [
                          _MonthChip(label: 'March'),
                          SizedBox(width: 8),
                          _MonthChip(label: 'April'),
                          SizedBox(width: 8),
                          _MonthChip(label: 'May', selected: true),
                          SizedBox(width: 8),
                          _MonthChip(label: 'June'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.only(left: 24),
                child: Divider(color: kBlue, thickness: 1.5, height: 1),
              ),
              const SizedBox(height: 14),

              // Custom range
              const _SectionLabel('or custom range'),
              const SizedBox(height: 10),
              const _DateField(label: 'From'),
              const SizedBox(height: 14),
              const _DateField(label: 'To'),
              const SizedBox(height: 36),

              // In the last
              const _SectionLabel('or in the last'),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Container(
                      width: 160,
                      height: 46,
                      decoration: BoxDecoration(
                        color: kFaded,
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 140,
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: kBlue),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('<',
                              style: TextStyle(
                                  color: kBlue, fontWeight: FontWeight.w800)),
                          Text('Weeks',
                              style: TextStyle(
                                  color: kBlue,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800)),
                          Text('>',
                              style: TextStyle(
                                  color: kBlue, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // All time
              const _SectionLabel('or all time'),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 21),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  decoration: BoxDecoration(
                    color: kFaded,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Select All Time',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom action row
              Row(
                children: [
                  Expanded(flex: 1, child: Container(height: 2, color: kBlue)),
                  // Close button
                  GestureDetector(
                    onTap: () => Navigator.pop(context), // <-- Closes the calendar screen
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kPanel,
                        border: Border.all(color: kBlue, width: 5),
                      ),
                      child: const Icon(Icons.close, color: kBlue, size: 34),
                    ),
                  ),
                  Expanded(flex: 1, child: Container(height: 2, color: kBlue)),
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: kBlue),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check, color: kBlue, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'SET',
                          style: TextStyle(
                            color: kBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                      flex: 1,
                      child: Container(height: 2, color: kBlue)),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _MonthChip({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 124,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? kBlue : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: kBlue),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : kBlue,
          fontSize: 22,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Text(
        text,
        style: const TextStyle(
          color: kFaded,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;

  const _DateField({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: kBlue),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: kBlue,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'Add date',
            style: TextStyle(
              color: kFaded,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
