import 'package:flutter/material.dart';

import '../db/db_helper.dart';
import '../utils/category_style.dart';
import '../utils/date_filter.dart';
import '../utils/format.dart';
import '../utils/messages.dart';
import '../utils/theme.dart';
import '../widgets/form_widgets.dart';

// CATEGORIES (Figma): every category with its icon and its paid total in
// the DateFilter period. The search field filters the list; X closes;
// "Add Category" adds a new one; tapping a category edits or deletes it.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  // The 6 colours a new category can have.
  static const List<Color> colorChoices = [
    Color(0xFF2055AC), // blue
    Color(0xFF9B3DC4), // purple
    Color(0xFFDE4F70), // pink
    Color(0xFFFFA83F), // orange
    Color(0xFF3F8F87), // teal
    Color(0xFFFFD32A), // yellow
  ];

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final searchController = TextEditingController();
  bool loading = true;
  List<Map<String, dynamic>> categories = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> load() async {
    final rows = await DbHelper.categoryTotals(DateFilter.from, DateFilter.to);
    if (!mounted) return;
    setState(() {
      categories = rows;
      loading = false;
    });
  }

  // The categories whose name contains the search text.
  List<Map<String, dynamic>> get shown {
    final text = searchController.text.trim().toLowerCase();
    if (text.isEmpty) return categories;
    return categories
        .where((c) => (c['name'] as String).toLowerCase().contains(text))
        .toList();
  }

  // Add (category == null) or edit a category, then say what happened.
  Future<void> openCategory([Map<String, dynamic>? category]) async {
    final result = await showDialog<_CategoryResult>(
      context: context,
      builder: (context) =>
          MessageLayer(child: _CategoryDialog(category: category)),
    );
    if (result == null || !mounted) return;
    final name = category?['name'];
    switch (result) {
      case _CategoryResult.added:
        showSuccess(context, 'Category added');
      case _CategoryResult.saved:
        showSuccess(context, 'Category saved');
      case _CategoryResult.deleted:
        showSuccess(context, '$name deleted');
      case _CategoryResult.hidden:
        showSuccess(context, '$name deleted. Its expenses keep it.');
    }
    load();
  }

  @override
  Widget build(BuildContext context) {
    final list = shown;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FormTitle('CATEGORIES'),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  DateFilter.label,
                  style: const TextStyle(
                    color: formBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: searchController,
                style: formTextStyle,
                onChanged: (_) => setState(() {}),
                decoration: formDecoration('Search Categories').copyWith(
                  prefixIcon: const Icon(Icons.search, color: formBlue),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: formBlue),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: formBlue),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: formBlue, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No categories found',
                      style: TextStyle(color: formHint, fontSize: 16),
                    ),
                  ),
                )
              else
                for (final category in list) categoryRow(category),
            ],
          ),
        ),
      ),
      bottomNavigationBar: LineBottomBar(
        onClose: () => Navigator.pop(context),
        buttonText: 'Add Category',
        onPressed: openCategory,
      ),
    );
  }

  Widget categoryRow(Map<String, dynamic> category) {
    final color = categoryColor(category['color'] as int?);
    return GestureDetector(
      onTap: () => openCategory(category),
      child: Container(
        height: 62,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: formCardBlue,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: formBlue),
        ),
        child: Row(
          children: [
            TrueColors(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(
                  categoryIcon(category['icon'] as String?),
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                category['name'] as String,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: formBlue,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              formatPeso((category['total'] as num).toDouble()),
              style: const TextStyle(
                color: formBlue,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// What the category dialog did, so the list can say it and reload.
enum _CategoryResult { added, saved, deleted, hidden }

// "Add Category" / "Edit Category": a name, a colour (one of the 6, or a
// custom one) and an icon from the catalogue. Editing also offers Delete.
class _CategoryDialog extends StatefulWidget {
  final Map<String, dynamic>? category; // null = add a new one

  const _CategoryDialog({this.category});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final nameController = TextEditingController(
    text: widget.category?['name'] as String? ?? '',
  );
  late Color color = widget.category == null
      ? CategoriesScreen.colorChoices.first
      : categoryColor(widget.category!['color'] as int?);
  late String icon = widget.category?['icon'] as String? ?? 'category';
  bool saving = false;

  bool get editing => widget.category != null;

  // True when the colour is not one of the 6 ready-made ones.
  bool get isCustomColor => !CategoriesScreen.colorChoices.any(
    (c) => c.toARGB32() == color.toARGB32(),
  );

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> chooseCustomColor() async {
    final picked = await showDialog<Color>(
      context: context,
      builder: (context) => _CustomColorDialog(initial: color),
    );
    if (picked != null) setState(() => color = picked);
  }

  Future<void> chooseIcon() async {
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => _IconCatalogDialog(selected: icon, color: color),
    );
    if (picked != null) setState(() => icon = picked);
  }

  Future<void> save() async {
    if (saving) return;
    if (nameController.text.trim().isEmpty) {
      showError(context, 'Enter the category name');
      return;
    }
    saving = true;
    final error = editing
        ? await DbHelper.updateCategory(
            widget.category!['id'] as int,
            name: nameController.text,
            color: color.toARGB32(),
            icon: icon,
          )
        : await DbHelper.addCategory(
            nameController.text,
            color.toARGB32(),
            icon: icon,
          );
    saving = false;
    if (!mounted) return;
    if (error != null) {
      showError(context, error);
      return;
    }
    Navigator.pop(
      context,
      editing ? _CategoryResult.saved : _CategoryResult.added,
    );
  }

  Future<void> delete() async {
    final name = widget.category!['name'] as String;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text(
          'It will no longer be offered for new expenses. Expenses that '
          'already use it keep it in the history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final result = await DbHelper.deleteCategory(widget.category!['id'] as int);
    if (!mounted) return;
    if (result == null) {
      Navigator.pop(context, _CategoryResult.deleted);
    } else if (result == DbHelper.hidden) {
      Navigator.pop(context, _CategoryResult.hidden);
    } else {
      showError(context, result);
    }
  }

  Widget swatch({
    required Color fill,
    required bool selected,
    required VoidCallback onTap,
    Gradient? gradient,
    Widget? child,
    String? tooltip,
  }) {
    final circle = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: gradient == null ? fill : null,
          gradient: gradient,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? formBlue : Colors.white,
            width: 3,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 4,
              ),
          ],
        ),
        child: child,
      ),
    );
    return tooltip == null ? circle : Tooltip(message: tooltip, child: circle);
  }

  @override
  Widget build(BuildContext context) {
    const check = Icon(Icons.check, color: Colors.white, size: 18);
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        editing ? 'Edit Category' : 'Add Category',
        style: const TextStyle(color: formBlue, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormTextField(controller: nameController, hint: 'Category Name'),
            const SizedBox(height: 18),
            const Text('Colour', style: TextStyle(color: formBlue)),
            const SizedBox(height: 10),
            TrueColors(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final choice in CategoriesScreen.colorChoices)
                    swatch(
                      fill: choice,
                      selected: choice.toARGB32() == color.toARGB32(),
                      onTap: () => setState(() => color = choice),
                      child: choice.toARGB32() == color.toARGB32()
                          ? check
                          : null,
                    ),
                  // Custom colour: a rainbow until one is picked.
                  swatch(
                    fill: color,
                    selected: isCustomColor,
                    onTap: chooseCustomColor,
                    tooltip: 'Custom colour',
                    gradient: isCustomColor
                        ? null
                        : const SweepGradient(
                            colors: [
                              Colors.red,
                              Colors.yellow,
                              Colors.green,
                              Colors.cyan,
                              Colors.blue,
                              Colors.purple,
                              Colors.red,
                            ],
                          ),
                    child: isCustomColor
                        ? check
                        : const Icon(
                            Icons.colorize,
                            color: Colors.white,
                            size: 18,
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text('Icon', style: TextStyle(color: formBlue)),
            const SizedBox(height: 10),
            Row(
              children: [
                TrueColors(
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      categoryIcon(icon),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: chooseIcon,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: formBlue,
                    side: const BorderSide(color: formBlue),
                  ),
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: const Text('Choose icon'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (editing)
          TextButton(
            onPressed: delete,
            child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: formBlue)),
        ),
        TextButton(
          onPressed: save,
          child: Text(
            editing ? 'Save' : 'Add',
            style: const TextStyle(
              color: formBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

// Custom colour: hue, saturation and brightness sliders, or a hex code.
// Closes with the chosen colour.
class _CustomColorDialog extends StatefulWidget {
  final Color initial;

  const _CustomColorDialog({required this.initial});

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  late HSVColor hsv = HSVColor.fromColor(widget.initial);
  late final hexController = TextEditingController(text: hexOf(hsv.toColor()));

  static String hexOf(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  @override
  void dispose() {
    hexController.dispose();
    super.dispose();
  }

  void change(HSVColor next) {
    setState(() => hsv = next);
    hexController.text = hexOf(next.toColor());
  }

  // "#FF8800" or "ff8800" -> that colour.
  void readHex(String text) {
    final clean = text.trim().replaceFirst('#', '');
    final value = int.tryParse(clean, radix: 16);
    if (clean.length != 6 || value == null) {
      hexController.text = hexOf(hsv.toColor());
      return;
    }
    setState(() => hsv = HSVColor.fromColor(Color(0xFF000000 | value)));
  }

  Widget slider(
    String label,
    double value,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 82,
          child: Text(label, style: const TextStyle(color: formBlue)),
        ),
        Expanded(
          child: Slider(
            value: value,
            max: max,
            activeColor: formBlue,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Custom colour',
        style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TrueColors(
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: hsv.toColor(),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            slider('Hue', hsv.hue, 360, (v) => change(hsv.withHue(v))),
            slider(
              'Saturation',
              hsv.saturation,
              1,
              (v) => change(hsv.withSaturation(v)),
            ),
            slider('Brightness', hsv.value, 1, (v) => change(hsv.withValue(v))),
            TextField(
              controller: hexController,
              style: formTextStyle,
              decoration: formDecoration('#RRGGBB'),
              onSubmitted: readHex,
              onEditingComplete: () => readHex(hexController.text),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: formBlue)),
        ),
        TextButton(
          onPressed: () {
            readHex(hexController.text);
            Navigator.pop(context, hsv.toColor());
          },
          child: const Text(
            'Use colour',
            style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

// The icon catalogue: every icon in categoryIcons. Closes with its name.
class _IconCatalogDialog extends StatelessWidget {
  final String selected;
  final Color color;

  const _IconCatalogDialog({required this.selected, required this.color});

  @override
  Widget build(BuildContext context) {
    final names = categoryIcons.keys.toList();
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text(
        'Choose icon',
        style: TextStyle(color: formBlue, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 300,
        height: 360,
        child: GridView.builder(
          itemCount: names.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final name = names[index];
            final isSelected = name == selected;
            return Tooltip(
              message: name.replaceAll('_', ' '),
              child: InkWell(
                key: ValueKey('icon $name'),
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context, name),
                child: TrueColors(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? color : const Color(0xFFE8F3FC),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      categoryIcons[name],
                      color: isSelected ? Colors.white : formBlue,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: formBlue)),
        ),
      ],
    );
  }
}
