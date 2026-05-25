import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences is initialized in main.dart');
});

final authLocalRepositoryProvider = Provider<AuthLocalRepository>((ref) {
  return AuthLocalRepository(ref.watch(sharedPreferencesProvider));
});

class AuthLocalRepository {
  AuthLocalRepository(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  static const _tokenKey = 'x-auth-token';

  Future<void> setToken(String? token) async {
    if (token != null) {
      await _sharedPreferences.setString(_tokenKey, token);
    }
  }

  String? getToken() {
    return _sharedPreferences.getString(_tokenKey);
  }
}
