import 'package:shared_preferences/shared_preferences.dart';

import '../../core/error/failures.dart';
import '../../core/error/result.dart';
import '../../domain/entities/models.dart';
import '../../domain/repositories/auth_repository.dart';
import '../campus_store.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._store);

  static const _sessionKey = 'atrium.session.email';

  final CampusStore _store;

  @override
  Future<Result<AppUser>> login({
    required String email,
    required String password,
  }) async {
    final user = _store.authenticate(email, password);
    if (user == null) {
      return const Err(
        AuthFailure('Check the email and password, then try again.'),
      );
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, user.email);
    _store.log(user.name, 'Signed in as ${user.role.name}');
    return Success(user);
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  @override
  Future<AppUser?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null) return null;
    for (final user in _store.users) {
      if (user.email == email) return user;
    }
    return null;
  }
}
