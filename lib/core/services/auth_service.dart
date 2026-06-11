/// Simple in-memory auth service.
/// Stores registered users so login can validate against them.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final Map<String, _UserRecord> _users = {};
  _UserRecord? _currentUser;

  _UserRecord? get currentUser => _currentUser;

  /// Register a new user. Returns null on success, or an error message.
  String? register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String company,
    required String role,
  }) {
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      return 'An account with this email already exists.';
    }
    _users[key] = _UserRecord(
      email: key,
      password: password,
      firstName: firstName,
      lastName: lastName,
      company: company,
      role: role,
    );
    return null;
  }

  /// Login. Returns null on success, or an error message.
  String? login({required String email, required String password}) {
    final key = email.trim().toLowerCase();
    final user = _users[key];
    if (user == null) {
      return 'No account found with this email. Please register first.';
    }
    if (user.password != password) {
      return 'Incorrect password. Please try again.';
    }
    _currentUser = user;
    return null;
  }

  void logout() {
    _currentUser = null;
  }
}

class _UserRecord {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String company;
  final String role;

  const _UserRecord({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.company,
    required this.role,
  });
}
