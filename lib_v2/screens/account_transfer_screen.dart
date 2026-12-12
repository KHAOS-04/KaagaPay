import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db/db_helper.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/session.dart';
import '../widgets/form_widgets.dart';
import 'verification_screen.dart';

// ACCOUNT TRANSFER (Figma): move money between two family accounts.
// Source account card -> receiver's account number -> receiver's name
// (filled in automatically) -> amount -> PIN -> transfer.
class AccountTransferScreen extends StatefulWidget {
  const AccountTransferScreen({super.key});

  @override
  State<AccountTransferScreen> createState() => _AccountTransferScreenState();
}

class _AccountTransferScreenState extends State<AccountTransferScreen> {
  final numberController = TextEditingController();
  final nameController = TextEditingController();
  final amountController = TextEditingController();

  bool loading = true;
  bool sending = false;
  List<Map<String, dynamic>> accounts = [];
  int? sourceId;

  // The account found for the typed number (null if none).
  Map<String, dynamic>? receiver;
  // Counts the lookups, so an older, slower answer cannot overwrite a newer one.
  int lookupNumber = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    numberController.dispose();
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final rows = await DbHelper.getAccounts();
    if (!mounted) return;
    setState(() {
      accounts = rows;
      // The source must be one of the signed-in user's own accounts.
      // Default: their first account.
      final mine = myAccounts;
      if (!mine.any((a) => a['id'] == sourceId)) {
        sourceId = mine.isEmpty ? null : mine.first['id'] as int;
      }
      loading = false;
    });
  }

  // Only these can be the source: nobody may send money out of an account
  // that belongs to someone else.
  List<Map<String, dynamic>> get myAccounts =>
      accounts.where((a) => Session.owns(a['user_id'])).toList();

  Map<String, dynamic>? get source {
    for (final account in myAccounts) {
      if (account['id'] == sourceId) return account;
    }
    return null;
  }

  // "Carlo Mendoza" -> "Carlo"
  String firstName(Object? fullName) {
    final name = (fullName as String? ?? '').trim();
    return name.isEmpty ? '' : name.split(' ').first;
  }

  // "BDO - Carlo"
  String accountLabel(Map<String, dynamic> account) {
    return '${account['name']} - ${firstName(account['owner_name'])}';
  }

  // Runs every time the account number changes.
  Future<void> lookUpReceiver(String number) async {
    final myLookup = ++lookupNumber;
    if (number.trim().isEmpty) {
      setState(() {
        receiver = null;
        nameController.text = '';
      });
      return;
    }
    final found = await DbHelper.findAccountByNumber(number);
    if (!mounted || myLookup != lookupNumber) return;
    setState(() {
      receiver = found;
      nameController.text = found == null
          ? 'Account not found'
          : '${found['owner_name'] ?? ''} · ${found['name']}';
    });
  }

  // Bottom sheet with every family account; tapping one picks it.
  // The notebook icon: a list of every family account with its number.
  // Picking one fills in the Receiver's Account Number (and so the name).
  // The source account is shown but cannot be picked.
  Future<void> chooseReceiver() async {
    if (loading) return;
    FocusScope.of(context).unfocus();
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Family Accounts',
                    style: TextStyle(
                      color: formBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final account in accounts)
                        ListTile(
                          enabled: account['id'] != sourceId,
                          leading: Icon(
                            account['type'] == 'E-wallet'
                                ? Icons.account_balance_wallet_outlined
                                : Icons.account_balance_outlined,
                            color: formBlue,
                          ),
                          title: Text(
                            '${account['name']} - '
                            '${account['owner_name'] ?? ''}',
                            style: const TextStyle(
                              color: formBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            account['id'] == sourceId
                                ? '${account['account_number']} · '
                                      'Source account'
                                : '${account['account_number']}',
                            style: const TextStyle(color: formBlue),
                          ),
                          onTap: () => Navigator.pop(
                            context,
                            account['account_number'] as String,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    numberController.text = picked;
    await lookUpReceiver(picked);
  }

  Future<void> chooseSource() async {
    if (loading) return;
    if (myAccounts.isEmpty) {
      showError(
        context,
        'You have no account yet. Link one in Profile > Link Accounts',
      );
      return;
    }
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text(
                  'Choose Source Account',
                  style: TextStyle(
                    color: formBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  'You can only send money from your own accounts.',
                  style: TextStyle(color: formHint, fontSize: 13),
                ),
              ),
              for (final account in myAccounts)
                ListTile(
                  leading: const Icon(
                    Icons.account_balance_outlined,
                    color: formBlue,
                  ),
                  title: Text(
                    accountLabel(account),
                    style: const TextStyle(
                      color: formBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    formatPeso((account['balance'] as num).toDouble()),
                    style: const TextStyle(color: formBlue),
                  ),
                  trailing: account['id'] == sourceId
                      ? const Icon(Icons.check_circle, color: formBlue)
                      : null,
                  onTap: () => Navigator.pop(context, account['id'] as int),
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) setState(() => sourceId = picked);
  }

  Future<void> send() async {
    if (sending || loading) return;
    final from = source;
    final to = receiver;
    final amount = readAmount(amountController);

    if (from == null) {
      showError(
        context,
        'You have no account yet. Link one in Profile > Link Accounts',
      );
      return;
    }
    if (numberController.text.trim().isEmpty) {
      showError(context, "Enter the receiver's account number");
      return;
    }
    if (to == null) {
      showError(context, 'Account not found');
      return;
    }
    if (to['id'] == from['id']) {
      showError(context, 'You cannot transfer to the same account');
      return;
    }
    if (amount == null || amount <= 0) {
      showError(context, 'Enter an amount greater than 0');
      return;
    }
    // Checked here so nobody types a PIN for nothing. DbHelper.transfer
    // checks again with the balance as it is at that moment.
    if (amount > (from['balance'] as num).toDouble()) {
      showError(context, 'Not enough balance');
      return;
    }

    sending = true;
    try {
      final verified = await Verification.ask(context);
      if (!verified || !mounted) return;

      final error = await DbHelper.transfer(
        from['id'] as int,
        to['id'] as int,
        amount,
        userId: Session.userId, // checked again in the database
      );
      if (!mounted) return;
      if (error != null) {
        showError(context, error);
        await load(); // show the balance as it is now
        return;
      }

      // Read both new balances for the dialog.
      await load();
      if (!mounted) return;
      final newFrom = accounts.firstWhere((a) => a['id'] == from['id']);
      final newTo = accounts.firstWhere((a) => a['id'] == to['id']);
      await showSuccessDialog(amount, newFrom, newTo);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      messenger.removeCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('${formatPeso(amount)} transferred'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } finally {
      sending = false;
    }
  }

  Future<void> showSuccessDialog(
    double amount,
    Map<String, dynamic> from,
    Map<String, dynamic> to,
  ) {
    Widget balanceRow(Map<String, dynamic> account) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                accountLabel(account),
                style: const TextStyle(color: formBlue, fontSize: 15),
              ),
            ),
            Text(
              formatPeso((account['balance'] as num).toDouble()),
              style: const TextStyle(
                color: formBlue,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Transfer successful',
          style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${formatPeso(amount)} was sent. New balances:',
              style: const TextStyle(color: formBlue, fontSize: 15),
            ),
            const SizedBox(height: 12),
            balanceRow(from),
            balanceRow(to),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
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
                    const FormTitle('ACCOUNT TRANSFER'),
                    LabeledField(label: 'Source Account', child: sourceCard()),
                    LabeledField(
                      label: "Receiver's Account Number",
                      child: TextField(
                        controller: numberController,
                        style: formTextStyle,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: lookUpReceiver,
                        decoration: formDecoration('Enter Account Number')
                            .copyWith(
                              suffixIcon: IconButton(
                                tooltip: 'Choose from family accounts',
                                onPressed: chooseReceiver,
                                icon: const Icon(
                                  Icons.menu_book_outlined,
                                  color: formBlue,
                                ),
                              ),
                            ),
                      ),
                    ),
                    LabeledField(
                      label: "Receiver's Name",
                      child: TextField(
                        controller: nameController,
                        readOnly: true,
                        style: receiver == null
                            ? formTextStyle.copyWith(color: Colors.red.shade700)
                            : formTextStyle,
                        decoration: formDecoration('Filled in automatically')
                            .copyWith(
                              suffixIcon: const Icon(
                                Icons.person_outline,
                                color: formBlue,
                              ),
                            ),
                      ),
                    ),
                    LabeledField(
                      label: 'Enter Amount',
                      child: AmountField(
                        controller: amountController,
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
        buttonText: 'Transfer',
        buttonIcon: Icons.swap_horiz,
        onPressed: send,
      ),
    );
  }

  // The tappable card with the chosen source account and its balance.
  Widget sourceCard() {
    final account = source;
    return GestureDetector(
      onTap: chooseSource,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
        decoration: BoxDecoration(
          color: formCardBlue,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: formBlue),
        ),
        child: Row(
          children: [
            Expanded(
              child: account == null
                  ? const Text(
                      'Choose Account',
                      style: TextStyle(color: formHint, fontSize: 16),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        sourceRow(
                          Icons.account_balance_outlined,
                          accountLabel(account),
                          bold: true,
                        ),
                        const SizedBox(height: 14),
                        sourceRow(
                          Icons.account_balance_wallet_outlined,
                          formatPeso((account['balance'] as num).toDouble()),
                        ),
                      ],
                    ),
            ),
            const Icon(Icons.unfold_more, color: formBlue, size: 28),
          ],
        ),
      ),
    );
  }

  Widget sourceRow(IconData icon, String text, {bool bold = false}) {
    return Row(
      children: [
        Icon(icon, color: formBlue, size: 26),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: formBlue,
              fontSize: bold ? 18 : 17,
              fontWeight: bold ? FontWeight.bold : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
