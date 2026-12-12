import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db/db_helper.dart';
import '../utils/messages.dart';
import '../widgets/form_widgets.dart';

// ADD FAMILY MEMBER: a new person in the family (for example a child), who
// can then own accounts and log in with their own username, password and PIN.
// Gives back the new user's id (Navigator.pop(context, id)) after saving.
class AddFamilyMemberScreen extends StatefulWidget {
  const AddFamilyMemberScreen({super.key});

  static const List<String> roles = ['Family', 'OFW'];
  static const List<String> genders = ['Male', 'Female'];

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final phoneController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final pinController = TextEditingController();

  String role = 'Family';
  String? gender;
  bool saving = false;

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    phoneController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    pinController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    final ageText = ageController.text.trim();
    final age = ageText.isEmpty ? null : int.tryParse(ageText);

    if (nameController.text.trim().isEmpty) {
      showError(context, 'Enter the full name');
      return;
    }
    final badPhone = DbHelper.phoneProblem(
      phoneController.text,
      required: true,
    );
    if (badPhone != null) {
      showError(context, badPhone);
      return;
    }
    if (ageText.isNotEmpty && (age == null || age > 120)) {
      showError(context, 'Enter a valid age');
      return;
    }

    saving = true;
    final result = await DbHelper.addUser(
      fullName: nameController.text,
      username: usernameController.text,
      password: passwordController.text,
      pin: pinController.text,
      role: role,
      phone: phoneController.text,
      age: age,
      gender: gender,
    );
    saving = false;
    if (!mounted) return;

    if (result is String) {
      showError(context, result);
      return;
    }
    final firstName = nameController.text.trim().split(' ').first;
    showSuccess(context, '$firstName was added to the family');
    Navigator.pop(context, result as int);
  }

  Widget textField(
    TextEditingController controller,
    String hint, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    bool secret = false,
  }) {
    return TextField(
      controller: controller,
      style: formTextStyle,
      keyboardType: keyboard,
      inputFormatters: formatters,
      obscureText: secret,
      decoration: formDecoration(hint),
    );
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
              const FormTitle('FAMILY MEMBER'),
              LabeledField(
                label: 'Full Name',
                child: textField(nameController, 'Enter Full Name'),
              ),
              LabeledField(
                label: 'Role',
                child: FormDropdown<String>(
                  items: {for (final r in AddFamilyMemberScreen.roles) r: r},
                  value: role,
                  hint: 'Choose Role',
                  onChanged: (value) =>
                      setState(() => role = value ?? 'Family'),
                ),
              ),
              LabeledField(
                label: 'Gender',
                child: FormDropdown<String>(
                  items: {for (final g in AddFamilyMemberScreen.genders) g: g},
                  value: gender,
                  hint: 'Choose Gender (optional)',
                  onChanged: (value) => setState(() => gender = value),
                ),
              ),
              LabeledField(
                label: 'Age',
                child: textField(
                  ageController,
                  'Enter Age (optional)',
                  keyboard: TextInputType.number,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                ),
              ),
              LabeledField(
                label: 'Phone Number',
                child: textField(
                  phoneController,
                  'Enter Phone Number',
                  keyboard: TextInputType.phone,
                ),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'LOG IN DETAILS',
                  style: TextStyle(
                    color: formBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              LabeledField(
                label: 'Username',
                child: textField(usernameController, 'Enter Username'),
              ),
              LabeledField(
                label: 'Password',
                child: textField(
                  passwordController,
                  '6 or more characters',
                  secret: true,
                ),
              ),
              LabeledField(
                label: 'PIN',
                child: textField(
                  pinController,
                  '6-digit PIN',
                  keyboard: TextInputType.number,
                  secret: true,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // In bottomNavigationBar so SnackBars appear above the buttons.
      bottomNavigationBar: FormBottomBar(
        onBack: () => Navigator.pop(context),
        buttonText: 'Add Member',
        buttonIcon: Icons.person_add_alt_1_outlined,
        onPressed: save,
      ),
    );
  }
}
