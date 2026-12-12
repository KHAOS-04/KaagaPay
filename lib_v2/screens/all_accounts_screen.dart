import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/session.dart';
import '../widgets/form_widgets.dart';
import 'link_account_screen.dart';

// MANAGE ACCOUNTS (Figma): every family account. The gear renames or
// deletes an account; "Add Bank Account" opens Link Account.
class AllAccountsScreen extends StatefulWidget {
  const AllAccountsScreen({super.key});

  @override
  State<AllAccountsScreen> createState() => _AllAccountsScreenState();
}

// What the gear dialog gives back.
enum _GearAction { rename, delete }

class _AllAccountsScreenState extends State<AllAccountsScreen> {
  bool loading = true;
  List<Map<String, dynamic>> accounts = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final rows = await DbHelper.getAccounts();
    if (!mounted) return;
    setState(() {
      accounts = rows;
      loading = false;
    });
  }

  Future<void> openLinkAccount() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LinkAccountScreen()),
    );
    load();
  }

  // "Carlo Mendoza" -> "Carlo"
  String firstName(Object? fullName) {
    final name = (fullName as String? ?? '').trim();
    return name.isEmpty ? '' : name.split(' ').first;
  }

  // The gear: a dialog with the name to edit, Delete, Cancel and Save.
  Future<void> openSettings(Map<String, dynamic> account) async {
    // Only the owner may rename or remove an account.
    if (!Session.owns(account['user_id'])) {
      showError(
        context,
        'Only ${Session.firstName(account['owner_name'])} can change '
        '${account['name']}',
      );
      return;
    }
    final result = await showDialog<({_GearAction action, String name})>(
      context: context,
      builder: (context) =>
          _SettingsDialog(currentName: account['name'] as String),
    );
    if (!mounted || result == null) return;

    if (result.action == _GearAction.rename) {
      final newName = result.name.trim();
      if (newName.isEmpty) {
        showError(context, 'Enter the account name');
        return;
      }
      await DbHelper.renameAccount(account['id'] as int, newName);
      if (!mounted) return;
      showSuccess(context, 'Account renamed to $newName');
      load();
    } else {
      await deleteAccount(account);
    }
  }

  Future<void> deleteAccount(Map<String, dynamic> account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          'Delete ${account['name']}?',
          style: const TextStyle(color: formBlue, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'This cannot be undone. If the account has transactions, it is '
          'closed instead: it leaves every list, but its history is kept '
          'so everyone can still see it.',
          style: TextStyle(color: formBlue),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: formBlue)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(
                color: Colors.red.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await DbHelper.deleteAccount(
      account['id'] as int,
      userId: Session.userId,
    );
    if (!mounted) return;
    if (result == DbHelper.closed) {
      showSuccess(
        context,
        '${account['name']} was closed. Its history is kept.',
      );
    } else if (result != null) {
      showError(context, result);
      return;
    } else {
      showSuccess(context, '${account['name']} deleted');
    }
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FormTitle('MANAGE ACCOUNTS'),
              const SizedBox(height: 22),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (accounts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No accounts yet',
                      style: TextStyle(color: formHint, fontSize: 16),
                    ),
                  ),
                )
              else
                for (final account in accounts) ...[
                  accountCard(account),
                  const SizedBox(height: 18),
                ],
            ],
          ),
        ),
      ),
      // In bottomNavigationBar so SnackBars appear above the buttons.
      bottomNavigationBar: FormBottomBar(
        onBack: () => Navigator.pop(context),
        buttonText: 'Add Bank Account',
        onPressed: openLinkAccount,
      ),
    );
  }

  Widget accountCard(Map<String, dynamic> account) {
    final balance = (account['balance'] as num).toDouble();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 14),
      decoration: BoxDecoration(
        color: formCardBlue,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: formBlue),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                account['type'] == 'E-wallet'
                    ? Icons.account_balance_wallet_outlined
                    : Icons.account_balance_outlined,
                color: formBlue,
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${account['name']} - ${firstName(account['owner_name'])}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Account settings',
                onPressed: () => openSettings(account),
                icon: const Icon(Icons.settings_outlined, color: formBlue),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 38),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${account['account_number']}',
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 15,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatPeso(balance),
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// The gear dialog. It owns its text controller, so the controller is only
// disposed after the dialog has finished closing.
class _SettingsDialog extends StatefulWidget {
  final String currentName;

  const _SettingsDialog({required this.currentName});

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  late final TextEditingController controller = TextEditingController(
    text: widget.currentName,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void close(_GearAction action) {
    Navigator.pop(context, (action: action, name: controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Account settings',
        style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account Name',
            style: TextStyle(color: formBlue, fontSize: 15),
          ),
          const SizedBox(height: 8),
          FormTextField(controller: controller, hint: 'Enter Name'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => close(_GearAction.delete),
          child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: formBlue)),
        ),
        TextButton(
          onPressed: () => close(_GearAction.rename),
          child: const Text(
            'Save',
            style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
