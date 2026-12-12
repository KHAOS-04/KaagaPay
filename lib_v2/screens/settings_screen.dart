import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db/db_helper.dart';
import '../utils/messages.dart';
import '../utils/prefs.dart';
import '../utils/session.dart';
import '../widgets/form_widgets.dart';
import 'about_team_screen.dart';
import 'login_screen.dart';

// SETTINGS (Figma): one card of options and a LOGOUT button.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool fingerprintOff = false;
  bool notifications = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final off = await AppPrefs.getFingerprintOff();
    final allow = await AppPrefs.getNotifications();
    if (!mounted) return;
    setState(() {
      fingerprintOff = off;
      notifications = allow;
    });
  }

  Future<void> changePasscode() async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (context) => const MessageLayer(child: _ChangePinDialog()),
    );
    if (changed == true && mounted) showSuccess(context, 'Passcode changed');
  }

  Future<void> manageAccount() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => const MessageLayer(child: _ManageAccountDialog()),
    );
    if (saved == true && mounted) showSuccess(context, 'Account updated');
  }

  void comingSoon(String what) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text('$what is coming soon')));
  }

  void logout() {
    Session.user = null;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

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
              BackTitle('SETTINGS', onBack: () => Navigator.pop(context)),
              const SizedBox(height: 26),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: formCardBlue,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: formBlue),
                ),
                child: Column(
                  children: [
                    option('Change your passcode', onTap: changePasscode),
                    divider(),
                    option(
                      'Turn off fingerprint authentication',
                      trailing: FormSwitch(
                        value: fingerprintOff,
                        onChanged: (value) {
                          setState(() => fingerprintOff = value);
                          AppPrefs.setFingerprintOff(value);
                        },
                      ),
                    ),
                    divider(),
                    option(
                      'Allow Notifications',
                      trailing: FormSwitch(
                        value: notifications,
                        onChanged: (value) {
                          setState(() => notifications = value);
                          AppPrefs.setNotifications(value);
                        },
                      ),
                    ),
                    divider(),
                    option('Manage Account', onTap: manageAccount),
                    divider(),
                    option(
                      'Manage Link Devices',
                      onTap: () => comingSoon('Manage Link Devices'),
                    ),
                    divider(),
                    option(
                      'About the Team',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AboutTeamScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 8, 26, 40),
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: formBlue,
                foregroundColor: Colors.white,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text(
                'LOGOUT',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget divider() => Container(height: 1, color: formBlue);

  // One row: the text, then a switch or a ">" arrow.
  Widget option(String text, {VoidCallback? onTap, Widget? trailing}) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 58,
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: formBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            trailing ?? const Icon(Icons.chevron_right, color: formBlue),
          ],
        ),
      ),
    );
  }
}

// Dialog title and the Cancel / Save buttons shared by both dialogs.
AlertDialog _settingsDialog({
  required BuildContext context,
  required String title,
  required List<Widget> fields,
  required String saveText,
  required VoidCallback onSave,
}) {
  return AlertDialog(
    backgroundColor: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    title: Text(
      title,
      style: const TextStyle(color: formBlue, fontWeight: FontWeight.bold),
    ),
    content: SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, children: fields),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel', style: TextStyle(color: formBlue)),
      ),
      TextButton(
        onPressed: onSave,
        child: Text(
          saveText,
          style: const TextStyle(color: formBlue, fontWeight: FontWeight.bold),
        ),
      ),
    ],
  );
}

Widget _pinField(TextEditingController controller, String hint) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 6,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: formTextStyle,
      decoration: formDecoration(hint).copyWith(counterText: ''),
    ),
  );
}

// "Change your passcode": current PIN, then the new 6-digit PIN twice.
class _ChangePinDialog extends StatefulWidget {
  const _ChangePinDialog();

  @override
  State<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<_ChangePinDialog> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final againController = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    againController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    final userId = Session.userId;
    if (userId == null) {
      showError(context, 'Please log in again');
      return;
    }
    if (currentController.text.length != 6) {
      showError(context, 'Enter your current 6-digit PIN');
      return;
    }
    if (newController.text.length != 6) {
      showError(context, 'The new PIN must be 6 digits');
      return;
    }
    if (newController.text != againController.text) {
      showError(context, 'The new PINs do not match');
      return;
    }
    saving = true;
    final error = await DbHelper.changePin(
      userId,
      currentController.text,
      newController.text,
    );
    saving = false;
    if (!mounted) return;
    if (error != null) {
      showError(context, error);
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return _settingsDialog(
      context: context,
      title: 'Change your passcode',
      saveText: 'Change',
      onSave: save,
      fields: [
        _pinField(currentController, 'Current PIN'),
        _pinField(newController, 'New PIN'),
        _pinField(againController, 'New PIN again'),
      ],
    );
  }
}

// "Manage Account": full name, phone and age of the logged-in user.
class _ManageAccountDialog extends StatefulWidget {
  const _ManageAccountDialog();

  @override
  State<_ManageAccountDialog> createState() => _ManageAccountDialogState();
}

class _ManageAccountDialogState extends State<_ManageAccountDialog> {
  late final nameController = TextEditingController(
    text: Session.user?['full_name'] as String? ?? '',
  );
  late final phoneController = TextEditingController(
    text: Session.user?['phone'] as String? ?? '',
  );
  late final ageController = TextEditingController(
    text: Session.user?['age']?.toString() ?? '',
  );
  bool saving = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    ageController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    final userId = Session.userId;
    if (userId == null) {
      showError(context, 'Please log in again');
      return;
    }
    final name = nameController.text.trim();
    if (name.isEmpty) {
      showError(context, 'Enter your full name');
      return;
    }
    final phone = phoneController.text.trim();
    final badPhone = DbHelper.phoneProblem(phone);
    if (badPhone != null) {
      showError(context, badPhone);
      return;
    }
    int? age;
    if (ageController.text.trim().isNotEmpty) {
      age = int.tryParse(ageController.text.trim());
      if (age == null || age < 1 || age > 120) {
        showError(context, 'Enter a valid age');
        return;
      }
    }
    saving = true;
    final user = await DbHelper.updateProfile(
      userId,
      fullName: name,
      phone: phone,
      age: age,
    );
    saving = false;
    if (!mounted) return;
    if (user == null) {
      showError(context, 'Account not found');
      return;
    }
    Session.user = user;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    Widget gap(Widget field) =>
        Padding(padding: const EdgeInsets.only(bottom: 12), child: field);

    return _settingsDialog(
      context: context,
      title: 'Manage Account',
      saveText: 'Save',
      onSave: save,
      fields: [
        gap(FormTextField(controller: nameController, hint: 'Full Name')),
        gap(
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            style: formTextStyle,
            decoration: formDecoration('Phone'),
          ),
        ),
        gap(
          TextField(
            controller: ageController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: formTextStyle,
            decoration: formDecoration('Age'),
          ),
        ),
      ],
    );
  }
}
