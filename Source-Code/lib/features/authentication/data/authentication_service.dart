import '../../../core/models/user.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/role_session_service.dart';

class LocalAuthenticationService implements AuthService {
  LocalAuthenticationService._();

  static final LocalAuthenticationService instance =
      LocalAuthenticationService._();

  static const String demoAuthLabel =
      'Demo authentication - no credentials are sent to a server.';

  User? _currentUser;
  final Set<String> _demoAccounts = <String>{};
  final Map<String, String> _displayNames = <String, String>{};
  final Map<String, UserRole> _roles = <String, UserRole>{};

  @override
  Future<User> signIn({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      throw ArgumentError('Email and password are required.');
    }
    if (password.length < 8) {
      throw ArgumentError('Password must be at least 8 characters.');
    }

    String normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@') &&
        RegExp(r'^\+?[0-9\s\-]{7,15}$').hasMatch(normalizedEmail)) {
      normalizedEmail = '$normalizedEmail@demo.local';
    }
    final bool knownAccount = _demoAccounts.contains(normalizedEmail);
    if (!knownAccount && normalizedEmail != 'demo@seniorSync.test') {
      throw ArgumentError('No demo account was found for this email.');
    }

    final User user = User(
      id: 'local-user',
      name: _displayNames[normalizedEmail] ?? normalizedEmail.split('@').first,
      email: normalizedEmail,
      role: _roles[normalizedEmail] ?? UserRole.seniorCitizen,
    );
    _currentUser = user;
    await RoleSessionService.instance.saveSession(user);
    return user;
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      throw ArgumentError('Name, email, and password are required.');
    }
    if (name.trim().length < 2) {
      throw ArgumentError('Name must be at least 2 characters.');
    }
    if (password.length < 8) {
      throw ArgumentError('Password must be at least 8 characters.');
    }

    final User user = User(
      id: 'local-user',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      role: role == 'Organizer' ? UserRole.organizer : UserRole.seniorCitizen,
    );
    _demoAccounts.add(user.email);
    _displayNames[user.email] = user.name;
    _roles[user.email] = user.role;
    _currentUser = user;
    await RoleSessionService.instance.saveSession(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    await RoleSessionService.instance.clear();
  }

  @override
  Future<User?> currentUser() async {
    return _currentUser;
  }

  @override
  Future<void> requestPasswordReset(String emailOrMobile) async {
    if (emailOrMobile.trim().isEmpty) {
      throw ArgumentError('Enter an email address or mobile number.');
    }
  }

  @override
  Future<void> resetPassword({
    required String emailOrMobile,
    required String code,
    required String newPassword,
  }) async {
    if (emailOrMobile.trim().isEmpty ||
        code.trim().isEmpty ||
        newPassword.length < 8) {
      throw ArgumentError(
        'Enter your email or mobile, reset code, and an 8-character password.',
      );
    }
  }
}
