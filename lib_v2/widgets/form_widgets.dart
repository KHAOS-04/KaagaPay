import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/category_style.dart';
import '../utils/theme.dart';
import '../utils/format.dart';

// Shared pieces for the KaagaPay form screens (Add Expenses, Add Planned
// Payment, Planned Payments, Account Transfer), styled like the Figma design:
// centred title, regular blue labels, white fields with a thin blue border,
// a round "<" back button and a wide blue button at the bottom.

const Color formBlue = Color(0xFF2055AC);
const Color formHint = Color(0xFF8E8E93); // grey placeholder text
const Color formCardBlue = Color(0xFFE8F3FC); // light-blue cards

// Page padding: labels and the title line start 22 px from the edge,
// fields start 34 px from the edge (12 px further in), like in Figma.
const EdgeInsets formPagePadding = EdgeInsets.fromLTRB(22, 12, 22, 16);
const double formFieldInset = 12;

// Centred blue title with a line under it.
class FormTitle extends StatelessWidget {
  final String text;

  const FormTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 28),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: formBlue,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(height: 2, color: formBlue),
      ],
    );
  }
}

// A title like FormTitle with a round "<" back button on its left
// (Settings, About the Team, Search, Categories).
class BackTitle extends StatelessWidget {
  final String text;
  final VoidCallback onBack;

  const BackTitle(this.text, {super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            RoundBackButton(onTap: onBack),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 60), // balances the back button
          ],
        ),
        const SizedBox(height: 10),
        Container(height: 2, color: formBlue),
      ],
    );
  }
}

// Wrap a dialog or bottom sheet in this so the red and green SnackBars
// (showError / showSuccess) appear ON TOP of it instead of hidden behind it.
// Tapping outside the dialog still closes it.
class MessageLayer extends StatelessWidget {
  final Widget child;

  const MessageLayer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

// A blue label with its field under it (the field is indented a little).
class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final bool boldLabel;

  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.boldLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(
            label,
            style: TextStyle(
              color: formBlue,
              fontSize: boldLabel ? 18 : 16,
              fontWeight: boldLabel ? FontWeight.bold : FontWeight.w400,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: formFieldInset),
          child: child,
        ),
      ],
    );
  }
}

// White field with a thin blue border and rounded corners.
InputDecoration formDecoration(String hint) {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: formBlue, width: 1),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: formHint, fontSize: 16),
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: formBlue, width: 2),
    ),
  );
}

const TextStyle formTextStyle = TextStyle(
  color: formBlue,
  fontSize: 16,
  fontFamily: 'Roboto',
);

// Text field with the form look.
class FormTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  const FormTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: formTextStyle,
      maxLines: maxLines,
      minLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      decoration: formDecoration(hint),
    );
  }
}

// A money field with "PHP" on the right. Only digits and at most
// 2 decimals can be typed.
class AmountField extends StatelessWidget {
  final TextEditingController controller;
  final bool showDivider; // the small line before "PHP" (Planned, Transfer)

  const AmountField({
    super.key,
    required this.controller,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: formTextStyle,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      decoration: formDecoration('').copyWith(
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDivider) ...[
                Container(width: 1.5, height: 28, color: formBlue),
                const SizedBox(width: 14),
              ],
              const Text(
                'PHP',
                style: TextStyle(color: formHint, fontSize: 16),
              ),
            ],
          ),
        ),
        suffixIconConstraints: const BoxConstraints(minHeight: 0),
      ),
    );
  }
}

// Reads the amount typed in an AmountField. Gives null if it is not a number.
double? readAmount(TextEditingController controller) {
  return double.tryParse(controller.text.trim());
}

// The black ▼ used by the dropdowns in the design.
const Icon _dropdownArrow = Icon(
  Icons.arrow_drop_down,
  color: Colors.black,
  size: 32,
);

// Dropdown of accounts: "BDO · Carlo Mendoza (₱ 8,956.25)".
class AccountDropdown extends StatelessWidget {
  final List<Map<String, dynamic>> accounts;
  final int? value;
  final String hint;
  final ValueChanged<int?> onChanged;

  const AccountDropdown({
    super.key,
    required this.accounts,
    required this.value,
    required this.onChanged,
    this.hint = 'Choose Account',
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      isExpanded: true,
      style: formTextStyle,
      icon: _dropdownArrow,
      decoration: formDecoration(hint)
          .copyWith(contentPadding: const EdgeInsets.fromLTRB(16, 12, 8, 12)),
      borderRadius: BorderRadius.circular(14),
      items: [
        for (final account in accounts)
          DropdownMenuItem(
            value: account['id'] as int,
            child: Text(
              '${account['name']} · ${account['owner_name'] ?? ''} '
              '(${formatPeso((account['balance'] as num).toDouble())})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

// A dropdown with the form look, for simple lists of choices
// (for example Account Type or Account Holder Name).
class FormDropdown<T> extends StatelessWidget {
  final Map<T, String> items; // value -> text shown
  final T? value;
  final String hint;
  final ValueChanged<T?> onChanged;

  const FormDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      style: formTextStyle,
      icon: _dropdownArrow,
      decoration: formDecoration(hint)
          .copyWith(contentPadding: const EdgeInsets.fromLTRB(16, 12, 8, 12)),
      borderRadius: BorderRadius.circular(14),
      items: [
        for (final entry in items.entries)
          DropdownMenuItem<T>(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

// Dropdown of categories, each with its icon in its colour.
class CategoryDropdown extends StatelessWidget {
  final List<Map<String, dynamic>> categories;
  final int? value;
  final ValueChanged<int?> onChanged;

  const CategoryDropdown({
    super.key,
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      isExpanded: true,
      style: formTextStyle,
      icon: _dropdownArrow,
      decoration: formDecoration('Choose Category')
          .copyWith(contentPadding: const EdgeInsets.fromLTRB(16, 12, 8, 12)),
      borderRadius: BorderRadius.circular(14),
      items: [
        for (final category in categories)
          DropdownMenuItem(
            value: category['id'] as int,
            child: Row(
              children: [
                TrueColors(
                  child: Icon(
                    categoryIcon(category['icon'] as String?),
                    color: categoryColor(category['color'] as int?),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Text(category['name'] as String),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

// A field that opens a picker when tapped (for example the due date).
class PickerField extends StatelessWidget {
  final String text;
  final bool isPlaceholder;
  final IconData icon;
  final VoidCallback onTap;

  const PickerField({
    super.key,
    required this.text,
    required this.isPlaceholder,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: formBlue),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: isPlaceholder
                    ? const TextStyle(color: formHint, fontSize: 16)
                    : formTextStyle,
              ),
            ),
            Icon(icon, color: formBlue),
          ],
        ),
      ),
    );
  }
}

// Grey on/off switch from the design (blue when on).
class FormSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const FormSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return CupertinoSwitch(
      value: value,
      activeTrackColor: formBlue,
      inactiveTrackColor: const Color(0xFFCFCFD4),
      onChanged: onChanged,
    );
  }
}

// Round "<" back button (bottom-left of the form screens).
class RoundBackButton extends StatelessWidget {
  final VoidCallback onTap;

  const RoundBackButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: formBlue, width: 3.5),
        ),
        child: const Icon(Icons.chevron_left, color: formBlue, size: 36),
      ),
    );
  }
}

// Wide blue button with a shadow, e.g. "+ Add Expenses".
class BigBlueButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData icon;

  const BigBlueButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon = Icons.add,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: formBlue,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: Colors.black.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: Icon(icon, size: 22),
        label: Text(
          text,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
        ),
      ),
    );
  }
}

// Bottom of Add Expenses / Add Planned Payment / Account Transfer:
// "<" button on the left, wide blue button filling the rest.
// Put it in Scaffold.bottomNavigationBar so SnackBars appear above it.
class FormBottomBar extends StatelessWidget {
  final VoidCallback onBack;
  final String buttonText;
  final VoidCallback onPressed;
  final IconData buttonIcon;

  const FormBottomBar({
    super.key,
    required this.onBack,
    required this.buttonText,
    required this.onPressed,
    this.buttonIcon = Icons.add,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(34, 8, 34, 36),
        child: Row(
          children: [
            RoundBackButton(onTap: onBack),
            const SizedBox(width: 21),
            Expanded(
              child: BigBlueButton(
                text: buttonText,
                onPressed: onPressed,
                icon: buttonIcon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Bottom of the Planned Payments list, like the Choose Month screen:
// a line across, a round X on the left and a white pill button on the right.
class LineBottomBar extends StatelessWidget {
  final VoidCallback onClose;
  final String buttonText;
  final VoidCallback onPressed;

  const LineBottomBar({
    super.key,
    required this.onClose,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    Widget line() => Expanded(child: Container(height: 2, color: formBlue));

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 40),
        child: Row(
          children: [
            line(),
            GestureDetector(
              onTap: onClose,
              child: Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: formBlue, width: 5),
                ),
                child: const Icon(Icons.close, color: formBlue, size: 34),
              ),
            ),
            line(),
            GestureDetector(
              onTap: onPressed,
              child: Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: formBlue),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add, color: formBlue, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      buttonText,
                      style: const TextStyle(
                        color: formBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 24, child: Container(height: 2, color: formBlue)),
          ],
        ),
      ),
    );
  }
}
