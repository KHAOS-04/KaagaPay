import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db/db_helper.dart';
import '../utils/messages.dart';
import '../widgets/form_widgets.dart';
import 'add_family_member_screen.dart';

// LINK ACCOUNTS (Figma): adds a family bank account or e-wallet.
// Gives back true (Navigator.pop(context, true)) after an account is added.
class LinkAccountScreen extends StatefulWidget {
  const LinkAccountScreen({super.key});

  static const List<String> accountTypes = ['Bank', 'E-wallet'];

  // The last choice of the Account Holder Name dropdown: not a person, but
  // "+ Add family member", which opens the Add Family Member screen.
  static const int addMemberChoice = -1;

  @override
  State<LinkAccountScreen> createState() => _LinkAccountScreenState();
}

class _LinkAccountScreenState extends State<LinkAccountScreen> {
  final numberController = TextEditingController();
  final nameController = TextEditingController();
  final balanceController = TextEditingController();

  bool loading = true;
  bool saving = false;
  List<Map<String, dynamic>> users = [];
  String? type;
  int? holderId;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    numberController.dispose();
    nameController.dispose();
    balanceController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final rows = await DbHelper.getUsers();
    if (!mounted) return;
    setState(() {
      users = rows;
      loading = false;
    });
  }

  // Opens Add Family Member; the new person is then chosen as the holder.
  Future<void> addFamilyMember() async {
    final newId = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (context) => const AddFamilyMemberScreen()),
    );
    final rows = await DbHelper.getUsers();
    if (!mounted) return;
    setState(() {
      users = rows;
      if (newId != null) holderId = newId;
      // Rebuild the dropdown so it shows the chosen person, not "+ Add".
      holderDropdownVersion++;
    });
  }

  int holderDropdownVersion = 0;

  Future<void> save() async {
    if (saving || loading) return;
    final number = numberController.text.trim();
    final name = nameController.text.trim();
    final balanceText = balanceController.text.trim();
    // An empty starting balance means 0.
    final balance = balanceText.isEmpty ? 0.0 : double.tryParse(balanceText);

    if (type == null) {
      showError(context, 'Choose the account type');
      return;
    }
    if (holderId == null) {
      showError(context, 'Choose the account holder');
      return;
    }
    if (number.length != 10) {
      showError(context, 'The account number must be exactly 10 digits');
      return;
    }
    if (name.isEmpty) {
      showError(context, 'Enter the account name');
      return;
    }
    if (balance == null) {
      showError(context, 'Enter a valid starting balance');
      return;
    }

    saving = true;
    final error = await DbHelper.addAccount(
      userId: holderId!,
      name: name,
      type: type!,
      accountNumber: number,
      balance: balance,
    );
    saving = false;
    if (!mounted) return;

    if (error != null) {
      showError(context, error);
      return;
    }
    showSuccess(context, '$name account linked');
    Navigator.pop(context, true);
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
                    const FormTitle('LINK ACCOUNTS'),
                    LabeledField(
                      label: 'Account Type',
                      child: FormDropdown<String>(
                        items: {
                          for (final t in LinkAccountScreen.accountTypes) t: t,
                        },
                        value: type,
                        hint: 'Choose Account Type',
                        onChanged: (value) => setState(() => type = value),
                      ),
                    ),
                    LabeledField(
                      label: 'Account Holder Name',
                      child: FormDropdown<int>(
                        key: ValueKey('holder $holderDropdownVersion'),
                        items: {
                          for (final user in users)
                            user['id'] as int: user['full_name'] as String,
                          LinkAccountScreen.addMemberChoice:
                              '+ Add family member',
                        },
                        value: holderId,
                        hint: 'Choose Account Holder',
                        onChanged: (value) {
                          if (value == LinkAccountScreen.addMemberChoice) {
                            addFamilyMember();
                          } else {
                            setState(() => holderId = value);
                          }
                        },
                      ),
                    ),
                    LabeledField(
                      label: 'Account Number',
                      child: TextField(
                        controller: numberController,
                        style: formTextStyle,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: formDecoration('Enter 10-digit Number'),
                      ),
                    ),
                    // Account Name and Starting balance are not in the Figma
                    // design, but a new account needs them.
                    LabeledField(
                      label: 'Account Name',
                      child: FormTextField(
                        controller: nameController,
                        hint: 'Enter Name (e.g. Landbank)',
                      ),
                    ),
                    LabeledField(
                      label: 'Starting Balance',
                      child: AmountField(
                        controller: balanceController,
                        showDivider: true,
                      ),
                    ),
                  ],
                ),
              ),
      ),
      // In bottomNavigationBar so SnackBars appear above the buttons.
      bottomNavigationBar: FormBottomBar(
        onBack: () => Navigator.pop(context),
        buttonText: 'Link Account',
        buttonIcon: Icons.link_rounded,
        onPressed: save,
      ),
    );
  }
}
