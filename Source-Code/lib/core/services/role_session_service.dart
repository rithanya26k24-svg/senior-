import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

class RoleSessionService {
  RoleSessionService._();

  static final RoleSessionService instance = RoleSessionService._();

  static const String _roleKey = 'senior_sync_role';
  static const String _emailKey = 'senior_sync_session_email';
  static const String _nameKey = 'senior_sync_session_name';
  static const String _userIdKey = 'senior_sync_session_user_id';
  static const String _selectedIndexKey = 'senior_sync_selected_navigation';

  UserRole? _role;
  String? _email;
  String? _name;
  String? _userId;
  int _selectedIndex = 0;

  UserRole? get role => _role;
  String? get email => _email;
  String? get name => _name;
  String? get userId => _userId;
  int get selectedIndex => _selectedIndex;

  Future<void> initialize() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? roleName = preferences.getString(_roleKey);
    _role = null;
    for (final UserRole role in UserRole.values) {
      if (role.name == roleName) {
        _role = role;
        break;
      }
    }
    _email = preferences.getString(_emailKey);
    _name = preferences.getString(_nameKey);
    _userId = preferences.getString(_userIdKey);
    _selectedIndex = preferences.getInt(_selectedIndexKey) ?? 0;
  }

  Future<void> saveSession(User user) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(_roleKey, user.role.name);
    await preferences.setString(_emailKey, user.email);
    await preferences.setString(_nameKey, user.name);
    await preferences.setString(_userIdKey, user.id);
    _role = user.role;
    _email = user.email;
    _name = user.name;
    _userId = user.id;
  }

  Future<void> saveSelectedIndex(int index) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_selectedIndexKey, index);
    _selectedIndex = index;
  }

  Future<void> clear() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove(_roleKey);
    await preferences.remove(_emailKey);
    await preferences.remove(_nameKey);
    await preferences.remove(_userIdKey);
    await preferences.remove(_selectedIndexKey);
    _role = null;
    _email = null;
    _name = null;
    _userId = null;
    _selectedIndex = 0;
  }

  bool get isSignedIn => _role != null && _email != null;
}
