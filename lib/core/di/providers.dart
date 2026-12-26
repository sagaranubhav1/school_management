import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/campus_store.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/campus_repository_impl.dart';
import '../../domain/entities/models.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/campus_repository.dart';
import '../../domain/usecases/login_usecase.dart';

final campusStoreProvider = Provider<CampusStore>(
  (ref) => CampusStore.seeded(),
);

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(campusStoreProvider));
});

final campusRepositoryProvider = Provider<CampusRepository>((ref) {
  return CampusRepositoryImpl(ref.watch(campusStoreProvider));
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

class AuthState {
  const AuthState({
    this.user,
    this.loading = false,
    this.restoring = false,
    this.error,
  });

  final AppUser? user;
  final bool loading;
  final bool restoring;
  final String? error;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AppUser? user,
    bool? loading,
    bool? restoring,
    String? error,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : user ?? this.user,
      loading: loading ?? this.loading,
      restoring: restoring ?? this.restoring,
      error: error,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState(restoring: true);

  Future<void> restore() async {
    final user = await ref.read(authRepositoryProvider).restoreSession();
    state = AuthState(user: user, restoring: false);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(loading: true, error: null);
    final result = await ref.read(loginUseCaseProvider)(
      email: email,
      password: password,
    );
    return result.fold(
      (failure) {
        state = AuthState(error: failure.message);
        return false;
      },
      (user) {
        state = AuthState(user: user);
        return true;
      },
    );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class CampusTick extends Notifier<int> {
  @override
  int build() => 0;

  CampusRepository get repo => ref.read(campusRepositoryProvider);

  void mutate(void Function(CampusRepository repo) action) {
    action(repo);
    state++;
  }
}

final campusTickProvider = NotifierProvider<CampusTick, int>(CampusTick.new);

class ThemeModeNotifier extends Notifier<bool> {
  static const _key = 'atrium.dark';

  @override
  bool build() {
    Future.microtask(restore);
    return false;
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }
}

final darkModeProvider = NotifierProvider<ThemeModeNotifier, bool>(
  ThemeModeNotifier.new,
);

class SelectedChildNotifier extends Notifier<String?> {
  static const _key = 'atrium.child';

  @override
  String? build() {
    Future.microtask(restore);
    return null;
  }

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(_key);
  }

  Future<void> select(String id) async {
    state = id;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, id);
  }
}

final selectedChildProvider = NotifierProvider<SelectedChildNotifier, String?>(
  SelectedChildNotifier.new,
);
