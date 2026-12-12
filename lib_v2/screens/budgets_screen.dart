import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/prefs.dart';
import '../widgets/form_widgets.dart';

// BUDGETS (Figma): "No Budgets" until a monthly budget is set. + opens the
// "Create budget" sheet; after that the screen shows the budget, this
// month's paid expenses and what is left.
class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  // This month's paid expenses (from the 1st of this month to the 1st of
  // next month). Quick Access uses it too.
  static Future<double> spentThisMonth() {
    final now = DateTime.now();
    return DbHelper.paidExpenseTotal(
      DateTime(now.year, now.month, 1),
      DateTime(now.year, now.month + 1, 1),
    );
  }

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  bool loading = true;
  ({String name, double amount})? budget;
  double spent = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final saved = await AppPrefs.getBudget();
    final total = await BudgetsScreen.spentThisMonth();
    if (!mounted) return;
    setState(() {
      budget = saved;
      spent = total;
      loading = false;
    });
  }

  Future<void> openCreateBudget() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (context) => _CreateBudgetSheet(current: budget),
    );
    if (saved != true || !mounted) return;
    showSuccess(context, 'Budget saved');
    load();
  }

  Future<void> removeBudget() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove budget?'),
        content: const Text('The monthly budget will be cleared.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await AppPrefs.clearBudget();
    if (!mounted) return;
    showSuccess(context, 'Budget removed');
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: formPagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FormTitle('BUDGETS'),
              const SizedBox(height: 18),
              const Text(
                'MONTHLY',
                style: TextStyle(
                  color: formBlue,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (budget == null)
                noBudget()
              else
                budgetCard(budget!),
            ],
          ),
        ),
      ),
      bottomNavigationBar: LineBottomBar(
        onClose: () => Navigator.pop(context),
        buttonText: budget == null ? 'Create Budget' : 'Edit Budget',
        onPressed: openCreateBudget,
      ),
    );
  }

  Widget noBudget() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 90),
      child: Column(
        children: [
          Text(
            'No Budgets',
            style: TextStyle(
              color: formBlue,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tap Create Budget to set how much the family\n'
            'can spend each month.',
            textAlign: TextAlign.center,
            style: TextStyle(color: formHint, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget budgetCard(({String name, double amount}) budget) {
    final left = budget.amount - spent;
    final used = budget.amount <= 0 ? 1.0 : (spent / budget.amount);
    final over = left < 0;

    Widget line(String label, double amount, {Color color = formBlue}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: formBlue, fontSize: 16),
              ),
            ),
            Text(
              formatPeso(amount),
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: formCardBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: formBlue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  budget.name,
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove budget',
                onPressed: removeBudget,
                icon: const Icon(Icons.delete_outline, color: formBlue),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: used.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: Colors.white,
              color: over ? Colors.red.shade700 : formBlue,
            ),
          ),
          const SizedBox(height: 12),
          line('Budget', budget.amount),
          line('Spent this month', spent),
          Container(height: 1, color: formBlue),
          line(
            over ? 'Over budget' : 'Left to spend',
            left,
            color: over ? Colors.red.shade700 : formBlue,
          ),
        ],
      ),
    );
  }
}

// "Create budget" (Figma Budgets_v2): Budget name and Budget amount, X closes
// and Set saves. Closes with true after saving.
class _CreateBudgetSheet extends StatefulWidget {
  final ({String name, double amount})? current;

  const _CreateBudgetSheet({required this.current});

  @override
  State<_CreateBudgetSheet> createState() => _CreateBudgetSheetState();
}

class _CreateBudgetSheetState extends State<_CreateBudgetSheet> {
  late final nameController = TextEditingController(
    text: widget.current?.name ?? '',
  );
  late final amountController = TextEditingController(
    text: widget.current == null
        ? ''
        : formatNumber(widget.current!.amount).replaceAll(',', ''),
  );

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> save(BuildContext messageContext) async {
    final name = nameController.text.trim();
    final amount = readAmount(amountController);
    if (name.isEmpty) {
      showError(messageContext, 'Enter the budget name');
      return;
    }
    if (amount == null || amount <= 0) {
      showError(messageContext, 'Enter a budget amount above 0');
      return;
    }
    await AppPrefs.setBudget(name, amount);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    // Its own ScaffoldMessenger, so the red SnackBars show above the sheet.
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.pop(context),
        ),
        bottomNavigationBar: Builder(
          builder: (messageContext) => Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFF2F2F4),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(30, 26, 30, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Create budget',
                          style: TextStyle(
                            color: formBlue,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Container(
                          height: 1.5,
                          color: formBlue,
                          margin: const EdgeInsets.only(top: 6, bottom: 18),
                        ),
                        LabeledField(
                          label: 'Budget name',
                          child: FormTextField(
                            controller: nameController,
                            hint: 'e.g. Family budget',
                          ),
                        ),
                        LabeledField(
                          label: 'Budget amount',
                          child: AmountField(controller: amountController),
                        ),
                      ],
                    ),
                  ),
                  LineBottomBar(
                    onClose: () => Navigator.pop(context),
                    buttonText: 'Set',
                    onPressed: () => save(messageContext),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
