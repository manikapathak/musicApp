import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotify_clone/core/models/user_model.dart';

final currentUserNotifierProvider =
    StateNotifierProvider<CurrentUserNotifier, UserModel?>((ref) {
  return CurrentUserNotifier();
});

class CurrentUserNotifier extends StateNotifier<UserModel?> {
  CurrentUserNotifier() : super(null);

  void addUser(UserModel user) {
    state = user;
  }
}
