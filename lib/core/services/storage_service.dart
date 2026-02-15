import 'package:hive_flutter/hive_flutter.dart';

import '../../features/auth/models/user_model.dart';

/// Local Storage Service (Hive) for user session only.
/// - Saves session on login so it persists across app restarts.
/// - Logout clears only this session box; submission data in
///   [LocalSubmissionService] is kept (persists after logout/login).
class StorageService {
  static const String _userBoxName = 'user';

  late Box<String> _userBox;

  /// Call once in main.dart before runApp()
  static Future<void> init() async {
    await Hive.initFlutter();
  }

  /// Open Hive box for user session.
  Future<void> openBoxes() async {
    _userBox = await Hive.openBox<String>(_userBoxName);
  }

  // ─── User Session (Hive) ───────────────────────────────────────────────────

  Future<void> saveUser(UserModel user) async {
    await _userBox.put('userId', user.id);
    await _userBox.put('email', user.email);
    if (user.token != null) {
      await _userBox.put('token', user.token!);
    }
  }

  UserModel? getUser() {
    final id = _userBox.get('userId');
    final email = _userBox.get('email');
    if (id == null || email == null) return null;
    final token = _userBox.get('token');
    return UserModel(id: id, email: email, token: token);
  }

  /// Clear session only. Submission history (in LocalSubmissionService) is not cleared.
  Future<void> clearUser() async {
    await _userBox.clear();
  }

  Future<void> clearUserSession() => clearUser();

  String? get userId => _userBox.get('userId');
  String? get userEmail => _userBox.get('email');
  String? get userToken => _userBox.get('token');
  bool get isLoggedIn => userId != null;
}
