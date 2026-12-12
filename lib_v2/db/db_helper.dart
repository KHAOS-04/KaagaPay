import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/format.dart';
import '../utils/hash.dart';

// All database code of KaagaPay lives in this class.
// Screens call its static functions directly, for example:
//   final db = await DbHelper.db;
class DbHelper {
  static const String _fileName = 'kaagapay.db';
  // Version 2 gave the demo accounts realistic account numbers.
  // Version 3 added accounts.closed (closed accounts keep their history).
  static const int _version = 4;

  // Demo account numbers: version 1 used simple counting numbers, version 2
  // uses numbers that look like real BDO / BPI / GCash accounts.
  static const Map<String, String> _newAccountNumbers = {
    '1234567890': bdoNumber,
    '2345678901': bpiNumber,
    '3456789012': gcashNumber,
  };
  static const String bdoNumber = '0048219357';
  static const String bpiNumber = '3109482671';
  static const String gcashNumber = '9175832046'; // GCash: mobile number

  // The open database. It stays null until the first time someone asks for it.
  static Database? _database;

  // Opens kaagapay.db the first time, then gives back the same connection.
  static Future<Database> get db async {
    _database ??= await _open();
    return _database!;
  }

  static Future<String> _path() async {
    return join(await getDatabasesPath(), _fileName);
  }

  static Future<Database> _open() async {
    return openDatabase(
      await _path(),
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Closes the database (the file stays). The next DbHelper.db opens it again.
  static Future<void> closeDatabase() async {
    await _database?.close();
    _database = null;
  }

  // Deletes the database file. The next call to DbHelper.db creates it
  // again with fresh demo data.
  static Future<void> resetDatabase() async {
    await _database?.close();
    _database = null;
    await deleteDatabase(await _path());
  }

  // Number of rows in a table, used by main() to check the demo data.
  static Future<int> countRows(String table) async {
    final database = await db;
    final result = await database.rawQuery('SELECT COUNT(*) FROM $table');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---------------------------------------------------------------------------
  // USERS
  // ---------------------------------------------------------------------------

  // Gives back the user's row if the username and password are right,
  // or null if they are wrong.
  static Future<Map<String, dynamic>?> login(
    String username,
    String password,
  ) async {
    final database = await db;
    final rows = await database.query(
      'users',
      where: 'username = ?',
      whereArgs: [username.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final user = rows.first;
    if (user['password_hash'] != hashText(password)) return null;

    // sqflite rows are read-only, so give back a normal copy.
    return Map<String, dynamic>.from(user);
  }

  // Changes the password only if the username and PIN match.
  // Gives back true if the password was changed.
  static Future<bool> resetPassword(
    String username,
    String pin,
    String newPassword,
  ) async {
    final database = await db;
    final changed = await database.update(
      'users',
      {'password_hash': hashText(newPassword)},
      where: 'username = ? AND pin_hash = ?',
      whereArgs: [username.trim().toLowerCase(), hashText(pin)],
    );
    return changed == 1;
  }

  // Only the owner of an account may spend from it. Gives back null if
  // userId owns the (open) account, or the reason it may not be used.
  static Future<String?> _ownerProblem(
    DatabaseExecutor txn,
    int accountId,
    int userId,
  ) async {
    final rows = await txn.rawQuery(
      '''
      SELECT a.user_id, a.name, a.closed, u.full_name
      FROM accounts a
      LEFT JOIN users u ON u.id = a.user_id
      WHERE a.id = ?
    ''',
      [accountId],
    );
    if (rows.isEmpty || rows.first['closed'] == 1) return 'Account not found';
    if (rows.first['user_id'] == userId) return null;
    final owner = ((rows.first['full_name'] as String?) ?? 'its owner')
        .split(' ')
        .first;
    return 'Only $owner can spend from ${rows.first['name']}';
  }

  // ---------------------------------------------------------------------------
  // TOTALS AND LISTS
  // Dates are ISO text, so "date >= from AND date < to" compares them as text,
  // which works because "2026-06-03T15:26" sorts the same way as the date.
  // ---------------------------------------------------------------------------

  // Reads the single number from a "SELECT SUM(...)" query (0 if no rows).
  static Future<double> _sum(String sql, [List<Object?>? args]) async {
    final database = await db;
    final result = await database.rawQuery(sql, args);
    final value = result.first.values.first;
    return value == null ? 0 : (value as num).toDouble();
  }

  // The money in all family accounts together.
  static Future<double> totalBalance() {
    return _sum('SELECT SUM(balance) FROM accounts');
  }

  // Paid expenses from "from" up to (not including) "to".
  static Future<double> paidExpenseTotal(DateTime from, DateTime to) {
    return _sum(
      "SELECT SUM(amount) FROM transactions "
      "WHERE kind = 'expense' AND status = 'paid' AND date >= ? AND date < ?",
      [toIsoText(from), toIsoText(to)],
    );
  }

  // All planned payments that are not paid yet.
  static Future<double> unpaidTotal() {
    return _sum(
      "SELECT SUM(amount) FROM transactions "
      "WHERE kind = 'expense' AND status = 'unpaid'",
    );
  }

  // Paid expenses in the period, newest first, with the names (and icon and
  // colour) of their category and account added to every row.
  static Future<List<Map<String, dynamic>>> expensesBetween(
    DateTime from,
    DateTime to,
  ) async {
    final database = await db;
    return database.rawQuery(
      '''
      SELECT t.*,
             c.name AS category_name,
             c.icon AS category_icon,
             c.color AS category_color,
             a.name AS account_name
      FROM transactions t
      LEFT JOIN categories c ON c.id = t.category_id
      LEFT JOIN accounts a ON a.id = t.account_id
      WHERE t.kind = 'expense' AND t.status = 'paid'
        AND t.date >= ? AND t.date < ?
      ORDER BY t.date DESC, t.id DESC
    ''',
      [toIsoText(from), toIsoText(to)],
    );
  }

  // Home's history: paid expenses AND transfers in the period, newest first.
  // Extra names on every row: category_*, account_name, account_user_id
  // (who owns the account the money left), to_account_name and
  // to_owner_name (for transfers).
  static Future<List<Map<String, dynamic>>> historyBetween(
    DateTime from,
    DateTime to,
  ) async {
    final database = await db;
    return database.rawQuery(
      '''
      SELECT t.*,
             c.name AS category_name,
             c.icon AS category_icon,
             c.color AS category_color,
             a.name AS account_name,
             a.user_id AS account_user_id,
             ou.full_name AS account_owner_name,
             ta.name AS to_account_name,
             tu.full_name AS to_owner_name
      FROM transactions t
      LEFT JOIN categories c ON c.id = t.category_id
      LEFT JOIN accounts a ON a.id = t.account_id
      LEFT JOIN users ou ON ou.id = a.user_id
      LEFT JOIN accounts ta ON ta.id = t.to_account_id
      LEFT JOIN users tu ON tu.id = ta.user_id
      WHERE t.status = 'paid' AND t.kind IN ('expense', 'transfer')
        AND t.date >= ? AND t.date < ?
      ORDER BY t.date DESC, t.id DESC
    ''',
      [toIsoText(from), toIsoText(to)],
    );
  }

  // Deletes a transaction and gives its money back.
  // Both steps happen inside one db.transaction, so either both happen
  // or neither does.
  // With userId, only the owner of the account may delete it (so nobody can
  // erase someone else's spending or put money back into their account).
  // Gives back null when it was deleted, or the reason it was not.
  static Future<String?> deleteTransaction(int id, {int? userId}) async {
    final database = await db;
    return database.transaction<String?>((txn) async {
      final rows = await txn.query(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isEmpty) return 'Transaction not found';
      final row = rows.first;
      if (userId != null) {
        final problem = await _ownerProblem(
          txn,
          row['account_id'] as int,
          userId,
        );
        if (problem != null) {
          return problem.replaceFirst('can spend from', 'can delete from');
        }
      }
      final amount = (row['amount'] as num).toDouble();

      if (row['kind'] == 'expense' && row['status'] == 'paid') {
        // A paid expense took money out, so put it back.
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [amount, row['account_id']],
        );
      } else if (row['kind'] == 'transfer') {
        // A transfer moved money, so move it back.
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance + ? WHERE id = ?',
          [amount, row['account_id']],
        );
        await txn.rawUpdate(
          'UPDATE accounts SET balance = balance - ? WHERE id = ?',
          [amount, row['to_account_id']],
        );
      }
      // An unpaid expense never changed a balance, so nothing to undo.

      await txn.delete('transactions', where: 'id = ?', whereArgs: [id]);
      return null;
    });
  }

  // ---------------------------------------------------------------------------
  // CATEGORIES AND ACCOUNTS
  // ---------------------------------------------------------------------------

  static Future<List<Map<String, dynamic>>> getCategories() async {
    final database = await db;
    // Deleted (hidden) categories are left out; their history stays.
    return database.query('categories', where: 'hidden = 0', orderBy: 'id');
  }

  // Every open family account, with its owner's name added as "owner_name".
  // Closed accounts are left out (their history is still kept).
  static Future<List<Map<String, dynamic>>> getAccounts() async {
    final database = await db;
    return database.rawQuery('''
      SELECT a.*, u.full_name AS owner_name
      FROM accounts a
      LEFT JOIN users u ON u.id = a.user_id
      WHERE a.closed = 0
      ORDER BY a.id
    ''');
  }

  // ---------------------------------------------------------------------------
  // EXPENSES AND PLANNED PAYMENTS
  // ---------------------------------------------------------------------------

  // Saves a paid expense and takes its amount out of the account.
  // Both happen inside one db.transaction. Only the account's owner may do
  // this: gives back null when saved, or the reason it was not.
  static Future<String?> addExpense({
    required int userId,
    required int accountId,
    required int categoryId,
    required String title,
    required String description,
    required double amount,
    required DateTime date,
  }) async {
    final database = await db;
    return database.transaction<String?>((txn) async {
      final problem = await _ownerProblem(txn, accountId, userId);
      if (problem != null) return problem;
      await txn.insert('transactions', {
        'user_id': userId,
        'account_id': accountId,
        'to_account_id': null,
        'category_id': categoryId,
        'kind': 'expense',
        'title': title,
        'description': description,
        'amount': amount,
        'status': 'paid',
        'recurring': 0,
        'due_date': null,
        'date': toIsoText(date),
      });
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE id = ?',
        [amount, accountId],
      );
      return null;
    });
  }

  // Saves an unpaid bill. No balance changes until it is marked as paid.
  // Only the account's owner may plan payments from it: gives back null
  // when saved, or the reason it was not.
  static Future<String?> addPlannedPayment({
    required int userId,
    required int accountId,
    required int categoryId,
    required String title,
    required double amount,
    required bool recurring,
    required DateTime dueDate,
  }) async {
    final database = await db;
    final problem = await _ownerProblem(database, accountId, userId);
    if (problem != null) return problem;
    await database.insert('transactions', {
      'user_id': userId,
      'account_id': accountId,
      'to_account_id': null,
      'category_id': categoryId,
      'kind': 'expense',
      'title': title,
      'description': '',
      'amount': amount,
      'status': 'unpaid',
      'recurring': recurring ? 1 : 0,
      'due_date': toIsoText(dueDate),
      'date': toIsoText(DateTime.now()),
    });
    return null;
  }

  // Unpaid bills (recurring or one-time), the soonest due date first,
  // with category and account names added.
  static Future<List<Map<String, dynamic>>> unpaidList(bool recurring) async {
    final database = await db;
    return database.rawQuery(
      '''
      SELECT t.*,
             c.name AS category_name,
             c.icon AS category_icon,
             c.color AS category_color,
             a.name AS account_name,
             a.user_id AS account_user_id,
             ou.full_name AS account_owner_name
      FROM transactions t
      LEFT JOIN categories c ON c.id = t.category_id
      LEFT JOIN accounts a ON a.id = t.account_id
      LEFT JOIN users ou ON ou.id = a.user_id
      WHERE t.kind = 'expense' AND t.status = 'unpaid' AND t.recurring = ?
      ORDER BY t.due_date, t.id
    ''',
      [recurring ? 1 : 0],
    );
  }

  // The same day one month later. If that month is shorter, use its last
  // day (Jan 31 -> Feb 28), because DateTime(2026, 2, 31) would be Mar 3.
  static DateTime oneMonthLater(DateTime date) {
    final lastDayOfNextMonth = DateTime(date.year, date.month + 2, 0).day;
    final day = date.day > lastDayOfNextMonth ? lastDayOfNextMonth : date.day;
    return DateTime(date.year, date.month + 1, day, date.hour, date.minute);
  }

  // Pays an unpaid bill, all inside one db.transaction:
  // status becomes 'paid', the date becomes now, the amount leaves the
  // account, and a recurring bill gets a new unpaid copy due a month later.
  // With userId, only the owner of the bill's account may pay it.
  // Gives back null when it was paid, or the reason it was not.
  static Future<String?> markAsPaid(int id, {int? userId}) async {
    final database = await db;
    return database.transaction<String?>((txn) async {
      final rows = await txn.query(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isEmpty || rows.first['status'] != 'unpaid') {
        return 'This bill is already paid';
      }
      final bill = rows.first;
      if (userId != null) {
        final problem = await _ownerProblem(
          txn,
          bill['account_id'] as int,
          userId,
        );
        if (problem != null) {
          return problem.replaceFirst('can spend from', 'can pay bills from');
        }
      }
      final amount = (bill['amount'] as num).toDouble();
      final now = toIsoText(DateTime.now());

      await txn.update(
        'transactions',
        {'status': 'paid', 'date': now},
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE id = ?',
        [amount, bill['account_id']],
      );

      if (bill['recurring'] == 1) {
        final due = DateTime.parse((bill['due_date'] as String?) ?? now);
        final copy = Map<String, dynamic>.from(bill);
        copy.remove('id'); // let SQLite give the copy a new id
        copy['due_date'] = toIsoText(oneMonthLater(due));
        copy['date'] = now;
        await txn.insert('transactions', copy);
      }
      return null;
    });
  }

  // ---------------------------------------------------------------------------
  // PIN, ACCOUNTS AND TRANSFERS
  // ---------------------------------------------------------------------------

  // True if the PIN is the user's PIN.
  static Future<bool> checkPin(int userId, String pin) async {
    final database = await db;
    final rows = await database.query(
      'users',
      columns: ['id'],
      where: 'id = ? AND pin_hash = ?',
      whereArgs: [userId, hashText(pin)],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  // Money in and out of one account in the current calendar month:
  //   income   = transfers received
  //   expenses = paid expenses + transfers sent
  static Future<({double income, double expenses})> accountMonthSummary(
    int accountId,
  ) async {
    final now = DateTime.now();
    final from = toIsoText(DateTime(now.year, now.month, 1));
    final to = toIsoText(DateTime(now.year, now.month + 1, 1));

    final income = await _sum(
      "SELECT SUM(amount) FROM transactions "
      "WHERE kind = 'transfer' AND to_account_id = ? "
      "AND date >= ? AND date < ?",
      [accountId, from, to],
    );
    final expenses = await _sum(
      "SELECT SUM(amount) FROM transactions "
      "WHERE account_id = ? AND status = 'paid' "
      "AND kind IN ('expense', 'transfer') "
      "AND date >= ? AND date < ?",
      [accountId, from, to],
    );
    return (income: income, expenses: expenses);
  }

  // Every paid expense and transfer of one account, newest first.
  // "money_in" is 1 for a transfer this account received, else 0.
  // "from_owner_name" is who sent a transfer, for "Transfer from ...".
  static Future<List<Map<String, dynamic>>> accountTransactions(
    int accountId,
  ) async {
    final database = await db;
    return database.rawQuery(
      '''
      SELECT t.*,
             CASE WHEN t.kind = 'transfer' AND t.to_account_id = ?
                  THEN 1 ELSE 0 END AS money_in,
             fu.full_name AS from_owner_name
      FROM transactions t
      LEFT JOIN accounts fa ON fa.id = t.account_id
      LEFT JOIN users fu ON fu.id = fa.user_id
      WHERE t.status = 'paid'
        AND (t.account_id = ? OR (t.kind = 'transfer' AND t.to_account_id = ?))
      ORDER BY t.date DESC, t.id DESC
    ''',
      [accountId, accountId, accountId],
    );
  }

  // The account with this account number, with its owner's full name as
  // "owner_name", or null if there is none.
  static Future<Map<String, dynamic>?> findAccountByNumber(
    String number,
  ) async {
    final database = await db;
    final rows = await database.rawQuery(
      '''
      SELECT a.*, u.full_name AS owner_name
      FROM accounts a
      LEFT JOIN users u ON u.id = a.user_id
      WHERE a.account_number = ? AND a.closed = 0
      LIMIT 1
    ''',
      [number.trim()],
    );
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  // Moves money from one account to another, all inside one db.transaction:
  // the source balance is read again (it may have changed since the screen
  // showed it), then the money leaves one account, arrives in the other,
  // and a 'transfer' row is saved.
  // Gives back null when it worked, or the reason it did not.
  // With userId, only the owner of the source account may send from it.
  static Future<String?> transfer(
    int fromId,
    int toId,
    double amount, {
    int? userId,
  }) async {
    if (amount <= 0) return 'Enter an amount greater than 0';
    if (fromId == toId) return 'You cannot transfer to the same account';

    final database = await db;
    return database.transaction<String?>((txn) async {
      if (userId != null) {
        final problem = await _ownerProblem(txn, fromId, userId);
        if (problem != null) return problem;
      }
      final source = await txn.query(
        'accounts',
        where: 'id = ? AND closed = 0',
        whereArgs: [fromId],
      );
      final receiver = await txn.rawQuery(
        '''
        SELECT a.*, u.full_name AS owner_name
        FROM accounts a
        LEFT JOIN users u ON u.id = a.user_id
        WHERE a.id = ? AND a.closed = 0
      ''',
        [toId],
      );
      if (source.isEmpty || receiver.isEmpty) return 'Account not found';

      final balance = (source.first['balance'] as num).toDouble();
      // Compare in centavos so 0.1 + 0.2 style rounding cannot block a
      // transfer of the exact balance.
      if ((amount * 100).round() > (balance * 100).round()) {
        return 'Not enough balance';
      }

      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE id = ?',
        [amount, fromId],
      );
      await txn.rawUpdate(
        'UPDATE accounts SET balance = balance + ? WHERE id = ?',
        [amount, toId],
      );
      await txn.insert('transactions', {
        'user_id': source.first['user_id'],
        'account_id': fromId,
        'to_account_id': toId,
        'category_id': null,
        'kind': 'transfer',
        'title': 'Transfer to ${receiver.first['owner_name'] ?? 'account'}',
        'description': '',
        'amount': amount,
        'status': 'paid',
        'recurring': 0,
        'due_date': null,
        'date': toIsoText(DateTime.now()),
      });
      return null;
    });
  }

  // ---------------------------------------------------------------------------
  // ANALYTICS
  // ---------------------------------------------------------------------------

  // Paid expenses in the period added up per category, biggest first.
  // Each row: name, color, icon, total.
  static Future<List<Map<String, dynamic>>> expenseByCategory(
    DateTime from,
    DateTime to,
  ) async {
    final database = await db;
    return database.rawQuery(
      '''
      SELECT COALESCE(c.name, 'Other') AS name,
             c.color AS color,
             c.icon AS icon,
             SUM(t.amount) AS total
      FROM transactions t
      LEFT JOIN categories c ON c.id = t.category_id
      WHERE t.kind = 'expense' AND t.status = 'paid'
        AND t.date >= ? AND t.date < ?
      GROUP BY t.category_id
      ORDER BY total DESC, name
    ''',
      [toIsoText(from), toIsoText(to)],
    );
  }

  // Every unpaid expense (one-time and recurring), biggest amount first,
  // with category and account names added.
  static Future<List<Map<String, dynamic>>> unpaidItems() async {
    final database = await db;
    return database.rawQuery('''
      SELECT t.*,
             c.name AS category_name,
             c.icon AS category_icon,
             c.color AS category_color,
             a.name AS account_name,
             a.user_id AS account_user_id,
             ou.full_name AS account_owner_name
      FROM transactions t
      LEFT JOIN categories c ON c.id = t.category_id
      LEFT JOIN accounts a ON a.id = t.account_id
      LEFT JOIN users ou ON ou.id = a.user_id
      WHERE t.kind = 'expense' AND t.status = 'unpaid'
      ORDER BY t.amount DESC, t.due_date, t.id
    ''');
  }

  // ---------------------------------------------------------------------------
  // PROFILE AND ACCOUNT MANAGEMENT
  // ---------------------------------------------------------------------------

  // Adds a family member who can log in with their own username, password
  // and PIN. Gives back the new user's id, or the reason it was not saved
  // as a String.
  static Future<Object> addUser({
    required String fullName,
    required String username,
    required String password,
    required String pin,
    required String role,
    required String phone,
    int? age,
    String? gender,
  }) async {
    final name = fullName.trim();
    final login = username.trim().toLowerCase();
    if (name.isEmpty) return 'Enter the full name';
    final badPhone = phoneProblem(phone, required: true);
    if (badPhone != null) return badPhone;
    if (!RegExp(r'^[a-z0-9_.]{3,}$').hasMatch(login)) {
      return 'The username needs 3 or more letters or numbers, no spaces';
    }
    if (password.length < 6) return 'The password needs 6 or more characters';
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) return 'The PIN must be 6 digits';

    final database = await db;
    return database.transaction<Object>((txn) async {
      final taken = await txn.query(
        'users',
        columns: ['id'],
        where: 'username = ?',
        whereArgs: [login],
      );
      if (taken.isNotEmpty) return 'This username is already taken';
      return txn.insert('users', {
        'username': login,
        'password_hash': hashText(password),
        'pin_hash': hashText(pin),
        'full_name': name,
        'phone': phone.trim(),
        'age': age,
        'gender': gender,
        'role': role,
      });
    });
  }

  // Every family member (for the Account Holder Name dropdown).
  static Future<List<Map<String, dynamic>>> getUsers() async {
    final database = await db;
    return database.query(
      'users',
      columns: ['id', 'full_name', 'role'],
      orderBy: 'id',
    );
  }

  // Saves a new account. Gives back null when it worked, or the reason.
  static Future<String?> addAccount({
    required int userId,
    required String name,
    required String type,
    required String accountNumber,
    required double balance,
  }) async {
    if (name.trim().isEmpty) return 'Enter the account name';
    if (!RegExp(r'^\d{10}$').hasMatch(accountNumber)) {
      return 'The account number must be exactly 10 digits';
    }
    if (balance < 0) return 'The starting balance cannot be negative';

    final database = await db;
    return database.transaction<String?>((txn) async {
      final used = await txn.query(
        'accounts',
        columns: ['id'],
        where: 'account_number = ?',
        whereArgs: [accountNumber],
      );
      if (used.isNotEmpty) return 'This account number is already used';
      await txn.insert('accounts', {
        'user_id': userId,
        'name': name.trim(),
        'type': type,
        'account_number': accountNumber,
        'balance': balance,
      });
      return null;
    });
  }

  static Future<void> renameAccount(int id, String name) async {
    final database = await db;
    await database.update(
      'accounts',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Removes an account whose balance is 0.
  //  * No transactions: the account is deleted.
  //  * It has history (transfers, expenses): it is CLOSED instead. It leaves
  //    every list and cannot send or receive money, but its transactions
  //    stay, so nobody's history changes.
  // Not allowed while money is left or bills are still unpaid.
  // With userId, only the owner may remove it.
  // Gives back null for deleted, DbHelper.closed for closed, or the reason
  // it was not removed.
  static const String closed = 'closed';

  static Future<String?> deleteAccount(int id, {int? userId}) async {
    final database = await db;
    return database.transaction<String?>((txn) async {
      final rows = await txn.query(
        'accounts',
        where: 'id = ? AND closed = 0',
        whereArgs: [id],
      );
      if (rows.isEmpty) return 'Account not found';
      final account = rows.first;
      if (userId != null) {
        final problem = await _ownerProblem(txn, id, userId);
        if (problem != null) {
          return problem.replaceFirst('can spend from', 'can remove');
        }
      }
      final balance = (account['balance'] as num).toDouble();
      if ((balance * 100).round() != 0) {
        return '${account['name']} still has ${formatPeso(balance)}. '
            'Transfer the money out first.';
      }
      final unpaid = await txn.rawQuery(
        "SELECT COUNT(*) FROM transactions "
        "WHERE account_id = ? AND status = 'unpaid'",
        [id],
      );
      if ((Sqflite.firstIntValue(unpaid) ?? 0) > 0) {
        return '${account['name']} still has unpaid planned payments. '
            'Mark them as paid first.';
      }
      final used = await txn.rawQuery(
        'SELECT COUNT(*) FROM transactions '
        'WHERE account_id = ? OR to_account_id = ?',
        [id, id],
      );
      if ((Sqflite.firstIntValue(used) ?? 0) > 0) {
        await txn.update(
          'accounts',
          {'closed': 1},
          where: 'id = ?',
          whereArgs: [id],
        );
        return closed;
      }
      await txn.delete('accounts', where: 'id = ?', whereArgs: [id]);
      return null;
    });
  }

  // ---------------------------------------------------------------------------
  // QUICK ACCESS: search, categories, settings
  // ---------------------------------------------------------------------------

  // Every transaction whose title contains the text (any case), newest
  // first: expenses, transfers and unpaid bills.
  static Future<List<Map<String, dynamic>>> searchTransactions(
    String text,
  ) async {
    final words = text.trim();
    if (words.isEmpty) return [];
    // % and _ are wildcards in LIKE, so escape them to search for them too.
    final pattern = words
        .replaceAll(r'\', r'\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    final database = await db;
    return database.rawQuery(
      r'''
      SELECT t.*, a.name AS account_name, c.name AS category_name
      FROM transactions t
      LEFT JOIN accounts a ON a.id = t.account_id
      LEFT JOIN categories c ON c.id = t.category_id
      WHERE t.title LIKE ? ESCAPE '\'
      ORDER BY t.date DESC, t.id DESC
    ''',
      ['%$pattern%'],
    );
  }

  // Every category with its paid expense total in the period (0 if none),
  // in the order they were added.
  static Future<List<Map<String, dynamic>>> categoryTotals(
    DateTime from,
    DateTime to,
  ) async {
    final database = await db;
    return database.rawQuery(
      '''
      SELECT c.*,
             COALESCE((
               SELECT SUM(t.amount) FROM transactions t
               WHERE t.category_id = c.id AND t.kind = 'expense'
                 AND t.status = 'paid' AND t.date >= ? AND t.date < ?
             ), 0) AS total
      FROM categories c
      WHERE c.hidden = 0
      ORDER BY c.id
    ''',
      [toIsoText(from), toIsoText(to)],
    );
  }

  // Adds a category. Gives back null when saved, or the reason it was not.
  // A deleted (hidden) category with the same name comes back instead.
  static Future<String?> addCategory(
    String name,
    int color, {
    String icon = 'category',
  }) async {
    final clean = name.trim();
    if (clean.isEmpty) return 'Enter the category name';
    final database = await db;
    return database.transaction<String?>((txn) async {
      final same = await txn.rawQuery(
        'SELECT id, hidden FROM categories WHERE LOWER(name) = LOWER(?)',
        [clean],
      );
      if (same.isNotEmpty && same.first['hidden'] == 0) {
        return '$clean is already a category';
      }
      if (same.isNotEmpty) {
        await txn.update(
          'categories',
          {'name': clean, 'icon': icon, 'color': color, 'hidden': 0},
          where: 'id = ?',
          whereArgs: [same.first['id']],
        );
        return null;
      }
      await txn.insert('categories', {
        'name': clean,
        'icon': icon,
        'color': color,
      });
      return null;
    });
  }

  // Renames a category and changes its colour and icon.
  // Gives back null when saved, or the reason it was not.
  static Future<String?> updateCategory(
    int id, {
    required String name,
    required int color,
    required String icon,
  }) async {
    final clean = name.trim();
    if (clean.isEmpty) return 'Enter the category name';
    final database = await db;
    return database.transaction<String?>((txn) async {
      final same = await txn.rawQuery(
        'SELECT id FROM categories WHERE LOWER(name) = LOWER(?) AND id != ?',
        [clean, id],
      );
      if (same.isNotEmpty) return '$clean is already a category';
      final changed = await txn.update(
        'categories',
        {'name': clean, 'icon': icon, 'color': color},
        where: 'id = ? AND hidden = 0',
        whereArgs: [id],
      );
      return changed == 0 ? 'Category not found' : null;
    });
  }

  // Deletes a category. One that transactions still use is only hidden,
  // so those transactions keep their category in the history.
  // Gives back null for deleted, DbHelper.hidden for hidden, or the reason
  // it was not deleted.
  static const String hidden = 'hidden';

  static Future<String?> deleteCategory(int id) async {
    final database = await db;
    return database.transaction<String?>((txn) async {
      final rows = await txn.query(
        'categories',
        where: 'id = ? AND hidden = 0',
        whereArgs: [id],
      );
      if (rows.isEmpty) return 'Category not found';
      final left = Sqflite.firstIntValue(
        await txn.rawQuery('SELECT COUNT(*) FROM categories WHERE hidden = 0'),
      );
      if ((left ?? 0) <= 1) return 'Keep at least one category';
      final used = Sqflite.firstIntValue(
        await txn.rawQuery(
          'SELECT COUNT(*) FROM transactions WHERE category_id = ?',
          [id],
        ),
      );
      if ((used ?? 0) > 0) {
        await txn.update(
          'categories',
          {'hidden': 1},
          where: 'id = ?',
          whereArgs: [id],
        );
        return hidden;
      }
      await txn.delete('categories', where: 'id = ?', whereArgs: [id]);
      return null;
    });
  }

  // Changes the PIN if the current one is right.
  // Gives back null when changed, or the reason it was not.
  static Future<String?> changePin(
    int userId,
    String currentPin,
    String newPin,
  ) async {
    if (!RegExp(r'^\d{6}$').hasMatch(newPin)) {
      return 'The new PIN must be 6 digits';
    }
    if (!await checkPin(userId, currentPin)) return 'Wrong current PIN';
    final database = await db;
    await database.update(
      'users',
      {'pin_hash': hashText(newPin)},
      where: 'id = ?',
      whereArgs: [userId],
    );
    return null;
  }

  // Saves the user's full name, phone and age, and gives back the updated
  // row (the same shape login gives) so Session.user can be replaced.
  static Future<Map<String, dynamic>?> updateProfile(
    int userId, {
    required String fullName,
    String? phone,
    int? age,
  }) async {
    final database = await db;
    await database.update(
      'users',
      {
        'full_name': fullName.trim(),
        'phone': (phone == null || phone.trim().isEmpty) ? null : phone.trim(),
        'age': age,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
    final rows = await database.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  // ---------------------------------------------------------------------------
  // CREATE TABLES + DEMO DATA (runs only once, when the file does not exist)
  // ---------------------------------------------------------------------------

  // Runs once on a phone that still has an older kaagapay.db, so its data
  // is kept and only what changed is updated.
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      for (final entry in _newAccountNumbers.entries) {
        await db.update(
          'accounts',
          {'account_number': entry.value},
          where: 'account_number = ?',
          whereArgs: [entry.key],
        );
      }
    }
    if (oldVersion < 3 && !await _hasColumn(db, 'accounts', 'closed')) {
      await db.execute(
        'ALTER TABLE accounts ADD COLUMN closed INTEGER NOT NULL DEFAULT 0',
      );
    }
    if (oldVersion < 4) {
      // Deleted categories that still have history are only hidden.
      if (!await _hasColumn(db, 'categories', 'hidden')) {
        await db.execute(
          'ALTER TABLE categories ADD COLUMN hidden INTEGER NOT NULL DEFAULT 0',
        );
      }
      // Maria got a phone number.
      await db.update('users', {
        'phone': mariaPhone,
      }, where: "username = 'maria' AND (phone IS NULL OR phone = '')");
    }
  }

  // Checks a phone number: digits with optional spaces, dashes or a
  // leading +, 10 to 13 digits (e.g. "0917 305 8824" or "+63 917 305 8824").
  // Gives back null when fine (or empty and not required), else the reason.
  static String? phoneProblem(String? phone, {bool required = false}) {
    final text = (phone ?? '').trim();
    if (text.isEmpty) return required ? 'Enter the phone number' : null;
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^\+?[0-9 -]+$').hasMatch(text) ||
        digits.length < 10 ||
        digits.length > 13) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static Future<bool> _hasColumn(
    Database db,
    String table,
    String column,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    return columns.any((c) => c['name'] == column);
  }

  static const String mariaPhone = '0917 305 8824';

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        pin_hash TEXT NOT NULL,
        full_name TEXT NOT NULL,
        phone TEXT,
        age INTEGER,
        gender TEXT,
        role TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        account_number TEXT NOT NULL UNIQUE,
        balance REAL NOT NULL DEFAULT 0,
        closed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        icon TEXT NOT NULL,
        color INTEGER NOT NULL,
        hidden INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        account_id INTEGER NOT NULL,
        to_account_id INTEGER,
        category_id INTEGER,
        kind TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        amount REAL NOT NULL,
        status TEXT NOT NULL,
        recurring INTEGER NOT NULL DEFAULT 0,
        due_date TEXT,
        date TEXT NOT NULL
      )
    ''');

    await _insertDemoData(db);
  }

  static Future<void> _insertDemoData(Database db) async {
    // USERS (passwords and PINs are saved as hashes)
    final carloId = await db.insert('users', {
      'username': 'carlo',
      'password_hash': hashText('carlo123'),
      'pin_hash': hashText('123456'),
      'full_name': 'Carlo Mendoza',
      'phone': '0909 911 2662',
      'age': 50,
      'gender': 'Male',
      'role': 'OFW',
    });
    final mariaId = await db.insert('users', {
      'username': 'maria',
      'password_hash': hashText('maria123'),
      'pin_hash': hashText('654321'),
      'full_name': 'Maria Mendoza',
      'phone': mariaPhone,
      'age': null,
      'gender': 'Female',
      'role': 'Family',
    });

    // ACCOUNTS (these balances are already final)
    final bdoId = await db.insert('accounts', {
      'user_id': carloId,
      'name': 'BDO',
      'type': 'Bank',
      'account_number': bdoNumber,
      'balance': 8956.25,
    });
    final bpiId = await db.insert('accounts', {
      'user_id': carloId,
      'name': 'BPI',
      'type': 'Bank',
      'account_number': bpiNumber,
      'balance': 46956.25,
    });
    final gcashId = await db.insert('accounts', {
      'user_id': mariaId,
      'name': 'Gcash',
      'type': 'E-wallet',
      'account_number': gcashNumber,
      'balance': 2250.50,
    });

    // CATEGORIES (icon = Material icon name, color = 0xAARRGGBB)
    final categories = [
      {'name': 'Bills & Fees', 'icon': 'receipt_long', 'color': 0xFFFF985A},
      {'name': 'Food & Drinks', 'icon': 'local_drink', 'color': 0xFFFFA83F},
      {'name': 'Transport', 'icon': 'directions_bus', 'color': 0xFF9B3DC4},
      {'name': 'Shopping', 'icon': 'shopping_cart', 'color': 0xFFDE4F70},
      {'name': 'Social Life', 'icon': 'people', 'color': 0xFFF58ABC},
      {'name': 'Pet', 'icon': 'pets', 'color': 0xFFFFD32A},
      {'name': 'Vacation', 'icon': 'map', 'color': 0xFF9EDCF2},
      {'name': 'Education', 'icon': 'school', 'color': 0xFF2055AC},
      {'name': 'Entertainment', 'icon': 'play_circle', 'color': 0xFF4388C8},
    ];
    final categoryId = <String, int>{};
    for (final category in categories) {
      categoryId[category['name'] as String] = await db.insert(
        'categories',
        category,
      );
    }

    // DATES: this month and last month, counted from today.
    final now = DateTime.now();

    // A day this month, but never later than today.
    String thisMonth(int day, int hour, int minute) {
      final safeDay = day > now.day ? now.day : day;
      return toIsoText(DateTime(now.year, now.month, safeDay, hour, minute));
    }

    // A day last month. DateTime turns month 0 into December of last year.
    String lastMonth(int day, int hour, int minute) {
      return toIsoText(DateTime(now.year, now.month - 1, day, hour, minute));
    }

    // A due date this month (it may already be past, then it is overdue).
    String dueThisMonth(int day) {
      return toIsoText(DateTime(now.year, now.month, day, 9, 0));
    }

    // PAID EXPENSES (the balances above already include them)
    final paidExpenses = [
      // this month
      [
        carloId,
        bpiId,
        'Education',
        'Tuition',
        'ISAT-U Cashier Account',
        8500.0,
        thisMonth(3, 15, 26),
      ],
      [
        mariaId,
        gcashId,
        'Shopping',
        'Groceries',
        'SM Supermarket',
        2345.0,
        thisMonth(3, 11, 10),
      ],
      [
        carloId,
        bdoId,
        'Entertainment',
        'Netflix Family Subscription',
        'Netflix Corp.',
        2000.0,
        thisMonth(2, 20, 0),
      ],
      [
        carloId,
        bdoId,
        'Transport',
        'Gasoline',
        'Petron Station',
        500.0,
        thisMonth(2, 8, 30),
      ],
      [
        mariaId,
        gcashId,
        'Pet',
        'Dog Food',
        'Pet Express',
        1200.0,
        thisMonth(1, 16, 45),
      ],
      [
        mariaId,
        gcashId,
        'Food & Drinks',
        'Boba Tea',
        'Chatime',
        180.0,
        thisMonth(1, 14, 5),
      ],
      // last month
      [
        carloId,
        bpiId,
        'Vacation',
        'Beach Trip',
        'Boracay Resort',
        5500.0,
        lastMonth(20, 10, 0),
      ],
      [
        carloId,
        bdoId,
        'Bills & Fees',
        'Internet Bill',
        'PLDT',
        1699.0,
        lastMonth(15, 9, 15),
      ],
      [
        mariaId,
        gcashId,
        'Social Life',
        'Birthday Gift',
        'Ayala Mall',
        1500.0,
        lastMonth(12, 18, 20),
      ],
      [
        mariaId,
        gcashId,
        'Shopping',
        'Groceries',
        'Robinsons Supermarket',
        2780.0,
        lastMonth(8, 10, 40),
      ],
      [
        mariaId,
        gcashId,
        'Food & Drinks',
        'Family Dinner',
        'Jollibee',
        1250.0,
        lastMonth(5, 19, 0),
      ],
    ];
    for (final e in paidExpenses) {
      await db.insert('transactions', {
        'user_id': e[0],
        'account_id': e[1],
        'to_account_id': null,
        'category_id': categoryId[e[2]],
        'kind': 'expense',
        'title': e[3],
        'description': e[4],
        'amount': e[5],
        'status': 'paid',
        'recurring': 0,
        'due_date': null,
        'date': e[6],
      });
    }

    // UNPAID PLANNED PAYMENTS (they change no balance until marked as paid)
    final plannedPayments = [
      ['Monthly Rent', 'Landlord', 12000.0, dueThisMonth(28)],
      ['Electricity Bill', 'MORE Power', 3450.0, dueThisMonth(20)],
      ['Water Bill', 'MIWD', 800.0, dueThisMonth(25)],
    ];
    for (final p in plannedPayments) {
      await db.insert('transactions', {
        'user_id': carloId,
        'account_id': bdoId,
        'to_account_id': null,
        'category_id': categoryId['Bills & Fees'],
        'kind': 'expense',
        'title': p[0],
        'description': p[1],
        'amount': p[2],
        'status': 'unpaid',
        'recurring': 1,
        'due_date': p[3],
        'date': toIsoText(DateTime(now.year, now.month, 1, 8, 0)),
      });
    }
  }
}
