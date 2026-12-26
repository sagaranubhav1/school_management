import '../../core/error/result.dart';
import '../entities/models.dart';

abstract class AuthRepository {
  Future<Result<AppUser>> login({
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<AppUser?> restoreSession();
}
