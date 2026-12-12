import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/messages.dart';
import '../utils/session.dart';
import '../widgets/form_widgets.dart';

// "ADD EXPENSES": saves a paid expense dated now.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final nameController = TextEditingController();
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();

  bool loading = true;
  bool saving = false;
  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> accounts = [];
  int? categoryId;
  int? accountId;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    descriptionController.dispose();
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

  Future<void> save() async {
    if (saving || loading) return;
    final name = nameController.text.trim();
    final amount = readAmount(amountController);

    if (name.isEmpty) {
      showError(context, 'Enter the expense name');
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
    if (accountId == null) {
      showError(
        context,
        accounts.isEmpty
            ? 'You have no account yet. Link one in Profile > Link Accounts'
            : 'Choose an account',
      );
      return;
    }

    setState(() => saving = true);
    final error = await DbHelper.addExpense(
      userId: Session.userId ?? -1, // the database checks the owner again
      accountId: accountId!,
      categoryId: categoryId!,
      title: name,
      description: descriptionController.text.trim(),
      amount: amount,
      date: DateTime.now(),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => saving = false);
      showError(context, error);
      return;
    }

    showSuccess(context, 'Expense added');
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
                    const FormTitle('ADD EXPENSES'),
                    LabeledField(
                      label: 'Expenses Name',
                      child: FormTextField(
                        controller: nameController,
                        hint: 'Enter Name',
                      ),
                    ),
                    LabeledField(
                      label: 'Enter Amount',
                      child: AmountField(controller: amountController),
                    ),
                    LabeledField(
                      label: 'Category',
                      child: CategoryDropdown(
                        categories: categories,
                        value: categoryId,
                        onChanged: (id) => setState(() => categoryId = id),
                      ),
                    ),
                    // Not in the Figma design, but every expense needs one.
                    LabeledField(
                      label: 'Account',
                      child: AccountDropdown(
                        accounts: accounts,
                        value: accountId,
                        onChanged: (id) => setState(() => accountId = id),
                      ),
                    ),
                    LabeledField(
                      label: 'Description',
                      child: FormTextField(
                        controller: descriptionController,
                        hint: '',
                        maxLines: 7,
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
        buttonText: 'Add Expenses',
        onPressed: save,
      ),
    );
  }
}
