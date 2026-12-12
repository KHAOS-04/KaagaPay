// Remembers who is signed in while the app is open.
// LoginScreen fills it in; any screen can read it, for example:
//   final name = Session.user?['full_name'];
// It is a copy of the user's row from the users table.
class Session {
  static Map<String, dynamic>? user;

  // The signed-in user's id (null if nobody is signed in).
  static int? get userId => user?['id'] as int?;

  // True if the signed-in user owns the account with this user_id.
  // Only the owner may spend from an account.
  static bool owns(Object? accountUserId) {
    return userId != null && accountUserId == userId;
  }

  // "Maria Mendoza" -> "Maria"
  static String firstName(Object? fullName) {
    final name = (fullName as String? ?? '').trim();
    return name.isEmpty ? 'its owner' : name.split(' ').first;
  }
}
