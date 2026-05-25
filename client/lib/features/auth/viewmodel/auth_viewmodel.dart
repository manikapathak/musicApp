import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotify_clone/core/models/user_model.dart';
import 'package:spotify_clone/core/providers/current_user_notifier.dart';
import 'package:spotify_clone/features/auth/repositories/auth_local_repository.dart';
import 'package:spotify_clone/features/auth/repositories/auth_remote_repository.dart';

final authViewModelProvider =
    StateNotifierProvider<AuthViewModel, AsyncValue<UserModel>?>((ref) {
  return AuthViewModel(
    authRemoteRepository: ref.watch(authRemoteRepositoryProvider),
    authLocalRepository: ref.watch(authLocalRepositoryProvider),
    currentUserNotifier: ref.watch(currentUserNotifierProvider.notifier),
  );
});

class AuthViewModel extends StateNotifier<AsyncValue<UserModel>?> {
  AuthViewModel({
    required AuthRemoteRepository authRemoteRepository,
    required AuthLocalRepository authLocalRepository,
    required CurrentUserNotifier currentUserNotifier,
  })  : _authRemoteRepository = authRemoteRepository,
        _authLocalRepository = authLocalRepository,
        _currentUserNotifier = currentUserNotifier,
        super(null);

  final AuthRemoteRepository _authRemoteRepository;
  final AuthLocalRepository _authLocalRepository;
  final CurrentUserNotifier _currentUserNotifier;

  Future<void> signUpUser({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final res = await _authRemoteRepository.signup(
      name: name,
      email: email,
      password: password,
    );

    state = res.fold(
      (l) => AsyncValue.error(l.message, StackTrace.current),
      AsyncValue.data,
    );
  }

  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    final res = await _authRemoteRepository.login(
      email: email,
      password: password,
    );

    await res.fold(
      (l) async => state = AsyncValue.error(l.message, StackTrace.current),
      _loginSuccess,
    );
  }

  Future<void> _loginSuccess(UserModel user) async {
    await _authLocalRepository.setToken(user.token);
    _currentUserNotifier.addUser(user);
    state = AsyncValue.data(user);
  }

  Future<UserModel?> getData() async {
    state = const AsyncValue.loading();
    final token = _authLocalRepository.getToken();

    if (token == null) {
      state = null;
      return null;
    }

    final res = await _authRemoteRepository.getCurrentUserData(token);
    return res.fold(
      (l) => _getDataError(l.message),
      _getDataSuccess,
    );
  }

  UserModel? _getDataError(String message) {
    state = AsyncValue.error(message, StackTrace.current);
    return null;
  }

  UserModel _getDataSuccess(UserModel user) {
    _currentUserNotifier.addUser(user);
    state = AsyncValue.data(user);
    return user;
  }
}
