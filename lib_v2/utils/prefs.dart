import 'package:shared_preferences/shared_preferences.dart';

// Small settings kept on the phone with shared_preferences (not in the
// database): switches, dark mode, the monthly budget and the savings goal.
class AppPrefs {
  static const String _darkMode = 'dark_mode';
  static const String _fingerprintOff = 'fingerprint_off';
  static const String _notifications = 'allow_notifications';
  static const String _budgetName = 'budget_name';
  static const String _budgetAmount = 'budget_amount';
  static const String _savingsGoal = 'savings_goal';

  static const double defaultSavingsGoal = 5000;

  static Future<SharedPreferences> get _prefs =>
      SharedPreferences.getInstance();

  // DARK MODE
  static Future<bool> getDarkMode() async =>
      (await _prefs).getBool(_darkMode) ?? false;
  static Future<void> setDarkMode(bool on) async =>
      (await _prefs).setBool(_darkMode, on);

  // "Turn off fingerprint authentication" (off = the fingerprint key on the
  // PIN screen does not unlock).
  static Future<bool> getFingerprintOff() async =>
      (await _prefs).getBool(_fingerprintOff) ?? false;
  static Future<void> setFingerprintOff(bool off) async =>
      (await _prefs).setBool(_fingerprintOff, off);

  // "Allow Notifications" (only remembered; the app sends none yet).
  static Future<bool> getNotifications() async =>
      (await _prefs).getBool(_notifications) ?? true;
  static Future<void> setNotifications(bool on) async =>
      (await _prefs).setBool(_notifications, on);

  // MONTHLY BUDGET (null until one is set)
  static Future<({String name, double amount})?> getBudget() async {
    final prefs = await _prefs;
    final amount = prefs.getDouble(_budgetAmount);
    if (amount == null) return null;
    return (
      name: prefs.getString(_budgetName) ?? 'Monthly Budget',
      amount: amount,
    );
  }

  static Future<void> setBudget(String name, double amount) async {
    final prefs = await _prefs;
    await prefs.setString(_budgetName, name);
    await prefs.setDouble(_budgetAmount, amount);
  }

  static Future<void> clearBudget() async {
    final prefs = await _prefs;
    await prefs.remove(_budgetName);
    await prefs.remove(_budgetAmount);
  }

  // SAVINGS GOAL (Quick Access)
  static Future<double> getSavingsGoal() async =>
      (await _prefs).getDouble(_savingsGoal) ?? defaultSavingsGoal;
  static Future<void> setSavingsGoal(double goal) async =>
      (await _prefs).setDouble(_savingsGoal, goal);
}
