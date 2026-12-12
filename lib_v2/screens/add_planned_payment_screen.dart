import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/session.dart';
import '../widgets/form_widgets.dart';

// "PLANNED PAYMENTS" form: saves an unpaid bill (no balance change).
class AddPlannedPaymentScreen extends StatefulWidget {
  const AddPlannedPaymentScreen({super.key});

  @override
  State<AddPlannedPaymentScreen> createState() =>
      _AddPlannedPaymentScreenState();
}

class _AddPlannedPaymentScreenState extends State<AddPlannedPaymentScreen> {
  final nameController = TextEditingController();
  final amountController = TextEditingController();

  bool loading = true;
  bool saving = false;
  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> accounts = [];
  int? categoryId;
  int? accountId;
  bool recurring = false; // false = one-time (the default)
  DateTime? dueDate;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final newCategories = await DbHelper.getCategories();
    final newAccounts = await DbHelper.getAccounts();
    if (!mounted) return;
    setState(() {
      categories = newCategories;
      // Only the signed-in user's own accounts: nobody may spend from an
      // account that belongs to someone else. Start with the first one.
      accounts = newAccounts.where((a) => Session.owns(a['user_id'])).toList();
      if (accounts.isNotEmpty) accountId = accounts.first['id'] as int;
      loading = false;
    });
  }

  Future<void> pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null) setState(() => dueDate = picked);
  }

  Future<void> save() async {
    if (saving || loading) return;
    final name = nameController.text.trim();
    final amount = readAmount(amountController);

    if (name.isEmpty) {
      showError(context, 'Enter the planned payment name');
      return;
    }
    if (accountId == null) {
      showError(
        context,
        accounts.isEmpty
            ? 'You have no account yet. Link one in Profile > Link Accounts'
            : 'Choose an account',
      );
      return;
    }
    if (amount == null || amount <= 0) {
      showError(context, 'Enter an amount greater than 0');
      return;
    }
    if (categoryId == null) {
      showError(context, 'Choose a category');
      return;
    }
    if (dueDate == null) {
      showError(context, 'Pick a due date');
      return;
    }

    setState(() => saving = true);
    final error = await DbHelper.addPlannedPayment(
      userId: Session.userId ?? -1, // the database checks the owner again
      accountId: accountId!,
      categoryId: categoryId!,
      title: name,
      amount: amount,
      recurring: recurring,
      dueDate: dueDate!,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => saving = false);
      showError(context, error);
      return;
    }

    showSuccess(context, 'Planned payment added');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: formPagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FormTitle('PLANNED PAYMENTS'),
                    LabeledField(
                      label: 'Planned Payment Name',
                      child: FormTextField(
                        controller: nameController,
                        hint: 'Enter Name',
                      ),
                    ),
                    LabeledField(
                      label: 'Account',
                      child: AccountDropdown(
                        accounts: accounts,
                        value: accountId,
                        onChanged: (id) => setState(() => accountId = id),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Turning one switch on turns the other off.
                    _SwitchRow(
                      label: 'One-time payments',
                      value: !recurring,
                      onChanged: (on) => setState(() => recurring = !on),
                    ),
                    const SizedBox(height: 8),
                    _SwitchRow(
                      label: 'Recurring payments',
                      value: recurring,
                      onChanged: (on) => setState(() => recurring = on),
                    ),
                    const SizedBox(height: 8),
                    LabeledField(
                      label: 'Enter Amount',
                      child: AmountField(
                        controller: amountController,
                        showDivider: true,
                      ),
                    ),
                    // Category and Due date are not in the Figma design,
                    // but a bill needs them.
                    LabeledField(
                      label: 'Category',
                      child: CategoryDropdown(
                        categories: categories,
                        value: categoryId,
                        onChanged: (id) => setState(() => categoryId = id),
                      ),
                    ),
                    LabeledField(
                      label: 'Due date',
                      child: PickerField(
                        text: dueDate == null
                            ? 'Choose Due Date'
                            : formatDate(toIsoText(dueDate!)),
                        isPlaceholder: dueDate == null,
                        icon: Icons.calendar_month_outlined,
                        onTap: pickDueDate,
                      ),
                    ),
                  ],
                ),
              ),
      ),
      // The bottom bar sits in bottomNavigationBar, so SnackBars
      // appear above it instead of covering the buttons.
      bottomNavigationBar: FormBottomBar(
        onBack: () => Navigator.pop(context),
        buttonText: 'Add Planned Payment',
        onPressed: save,
      ),
    );
  }
}

// "One-time payments" or "Recurring payments" with its switch.
class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, right: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: formBlue,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          FormSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
