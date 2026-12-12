import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../utils/date_filter.dart';
import '../utils/format.dart';
import '../utils/messages.dart';

const Color kBlue = Color(0xFF1A4FA3);
const Color kPanel = Color(0xFFDCE4F3);
const Color kFaded = Color(0xFF8DA8D3);

// Which kind of period the user picked last. The last choice made wins.
enum _Choice { none, month, range, weeks, allTime }

class ChooseMonthScreen extends StatefulWidget {
  const ChooseMonthScreen({super.key});

  @override
  State<ChooseMonthScreen> createState() => _ChooseMonthScreenState();
}

class _ChooseMonthScreenState extends State<ChooseMonthScreen> {
  static const double _chipWidth = 124;
  static const double _chipGap = 8;

  final int year = DateTime.now().year;
  final ScrollController monthScroll = ScrollController();

  _Choice choice = _Choice.none;
  int selectedMonth = DateTime.now().month; // 1 = January
  DateTime? rangeFrom;
  DateTime? rangeTo;
  int weeks = 1;

  @override
  void initState() {
    super.initState();
    // Start with the month that Home is showing now (if it is a month).
    if (DateFilter.isWholeMonth && DateFilter.from.year == year) {
      choice = _Choice.month;
      selectedMonth = DateFilter.from.month;
    }
    // After the first frame, scroll so the selected month chip is visible.
    WidgetsBinding.instance.addPostFrameCallback((_) => scrollToMonth());
  }

  @override
  void dispose() {
    monthScroll.dispose();
    super.dispose();
  }

  void scrollToMonth() {
    if (!mounted || !monthScroll.hasClients) return;
    final screenWidth = MediaQuery.of(context).size.width;
    final offset =
        (selectedMonth - 1) * (_chipWidth + _chipGap) -
        (screenWidth - _chipWidth) / 2;
    monthScroll.jumpTo(offset.clamp(0.0, monthScroll.position.maxScrollExtent));
  }

  Future<void> pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? rangeFrom : rangeTo) ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        rangeFrom = picked;
      } else {
        rangeTo = picked;
      }
      choice = _Choice.range;
    });
  }

  void changeWeeks(int change) {
    setState(() {
      weeks = (weeks + change).clamp(1, 12);
      choice = _Choice.weeks;
    });
  }

  // SET: save the choice into DateFilter and go back.
  void save() {
    switch (choice) {
      case _Choice.none:
        break; // nothing picked, keep the old period
      case _Choice.month:
        DateFilter.setMonth(year, selectedMonth);
        break;
      case _Choice.range:
        if (rangeFrom == null || rangeTo == null) {
          showError(context, 'Pick both a From and a To date');
          return;
        }
        if (rangeFrom!.isAfter(rangeTo!)) {
          showError(context, 'From must be on or before To');
          return;
        }
        DateFilter.setRange(rangeFrom!, rangeTo!);
        break;
      case _Choice.weeks:
        DateFilter.setLastWeeks(weeks);
        break;
      case _Choice.allTime:
        DateFilter.setAllTime();
        break;
    }
    Navigator.pop(context);
  }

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

                      // Month chips, January to December of this year
                      SizedBox(
                        height: 62,
                        child: ListView.separated(
                          controller: monthScroll,
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: 12,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: _chipGap),
                          itemBuilder: (context, index) {
                            final month = index + 1;
                            return GestureDetector(
                              onTap: () => setState(() {
                                selectedMonth = month;
                                choice = _Choice.month;
                              }),
                              child: _MonthChip(
                                label: DateFormat('MMMM')
                                    .format(DateTime(year, month)),
                                selected:
                                    choice == _Choice.month &&
                                    selectedMonth == month,
                              ),
                            );
                          },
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
                      _DateField(
                        label: 'From',
                        value: rangeFrom,
                        active: choice == _Choice.range,
                        onTap: () => pickDate(isFrom: true),
                      ),
                      const SizedBox(height: 14),
                      _DateField(
                        label: 'To',
                        value: rangeTo,
                        active: choice == _Choice.range,
                        onTap: () => pickDate(isFrom: false),
                      ),
                      const SizedBox(height: 36),

                      // In the last ... weeks
                      const _SectionLabel('or in the last'),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => changeWeeks(0),
                              child: Container(
                                width: 160,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: choice == _Choice.weeks
                                      ? kBlue
                                      : kFaded,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  '$weeks',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 140,
                              height: 46,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: kBlue),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _ArrowButton(
                                    text: '<',
                                    onTap: () => changeWeeks(-1),
                                  ),
                                  Text(
                                    weeks == 1 ? 'Week' : 'Weeks',
                                    style: const TextStyle(
                                      color: kBlue,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  _ArrowButton(
                                    text: '>',
                                    onTap: () => changeWeeks(1),
                                  ),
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
                        child: GestureDetector(
                          onTap: () => setState(() {
                            choice = _Choice.allTime;
                          }),
                          child: Container(
                            height: 46,
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            decoration: BoxDecoration(
                              color: choice == _Choice.allTime ? kBlue : kFaded,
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
                  // Close button: go back without changes
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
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
                  // SET button: save the choice
                  GestureDetector(
                    onTap: save,
                    child: Container(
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
                  ),
                  Expanded(flex: 1, child: Container(height: 2, color: kBlue)),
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
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : kBlue,
              fontSize: 22,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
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
  final DateTime? value;
  final bool active;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: kBlue, width: active ? 2.5 : 1),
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
            Text(
              value == null ? 'Add date' : formatDate(toIsoText(value!)),
              style: TextStyle(
                color: value == null ? kFaded : kBlue,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// The small < and > buttons, with a bigger area that is easy to tap.
class _ArrowButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _ArrowButton({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 36,
        height: 46,
        child: Center(
          child: Text(
            text,
            style: const TextStyle(color: kBlue, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
