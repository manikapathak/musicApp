import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotify_clone/core/providers/current_user_notifier.dart';
import 'package:spotify_clone/core/utils.dart';
import 'package:spotify_clone/features/home/models/fav_song_model.dart';
import 'package:spotify_clone/features/home/models/song_model.dart';
import 'package:spotify_clone/features/home/repositories/home_local_repository.dart';
import 'package:spotify_clone/features/home/repositories/home_repository.dart';

final getAllSongsProvider = FutureProvider<List<SongModel>>((ref) async {
  final token = ref.watch(currentUserNotifierProvider.select((user) {
    return user?.token;
  }));
  if (token == null) {
    return [];
  }

  final res = await ref.watch(homeRepositoryProvider).getAllSongs(token: token);
  return res.fold((l) => throw l.message, (r) => r);
});

final getFavSongsProvider = FutureProvider<List<SongModel>>((ref) async {
  final token = ref.watch(currentUserNotifierProvider.select((user) {
    return user?.token;
  }));
  if (token == null) {
    return [];
  }

  final res = await ref.watch(homeRepositoryProvider).getFavSongs(token: token);
  return res.fold((l) => throw l.message, (r) => r);
});

final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, AsyncValue<Object?>?>((ref) {
  return HomeViewModel(
    ref: ref,
    homeRepository: ref.watch(homeRepositoryProvider),
    homeLocalRepository: ref.watch(homeLocalRepositoryProvider),
  );
});

class HomeViewModel extends StateNotifier<AsyncValue<Object?>?> {
  HomeViewModel({
    required Ref ref,
    required HomeRepository homeRepository,
    required HomeLocalRepository homeLocalRepository,
  })  : _ref = ref,
        _homeRepository = homeRepository,
        _homeLocalRepository = homeLocalRepository,
        super(null);

  final Ref _ref;
  final HomeRepository _homeRepository;
  final HomeLocalRepository _homeLocalRepository;

  Future<void> uploadSong({
    required PickedFileData selectedAudio,
    required PickedFileData selectedThumbnail,
    required String songName,
    required String artist,
    required Color selectedColor,
  }) async {
    state = const AsyncValue.loading();
    final user = _ref.read(currentUserNotifierProvider);
    if (user == null) {
      state = AsyncValue.error('Please sign in again.', StackTrace.current);
      return;
    }

    final res = await _homeRepository.uploadSong(
      selectedAudio: selectedAudio,
      selectedThumbnail: selectedThumbnail,
      songName: songName,
      artist: artist,
      hexCode: rgbToHex(selectedColor),
      token: user.token,
    );

    state = res.fold(
      (l) => AsyncValue.error(l.message, StackTrace.current),
      AsyncValue.data,
    );
    _ref.invalidate(getAllSongsProvider);
  }

  List<SongModel> getRecentlyPlayedSongs() {
    return _homeLocalRepository.loadSongs();
  }

  Future<void> favSong({required String songId}) async {
    state = const AsyncValue.loading();
    final user = _ref.read(currentUserNotifierProvider);
    if (user == null) {
      state = AsyncValue.error('Please sign in again.', StackTrace.current);
      return;
    }

    final res = await _homeRepository.favSong(
      songId: songId,
      token: user.token,
    );

    state = res.fold(
      (l) => AsyncValue.error(l.message, StackTrace.current),
      (r) => _favSongSuccess(r, songId),
    );
  }

  AsyncValue<bool> _favSongSuccess(bool isFavorited, String songId) {
    final userNotifier = _ref.read(currentUserNotifierProvider.notifier);
    final user = _ref.read(currentUserNotifierProvider)!;

    if (isFavorited) {
      userNotifier.addUser(
        user.copyWith(
          favorites: [
            ...user.favorites,
            FavSongModel(id: '', song_id: songId, user_id: user.id),
          ],
        ),
      );
    } else {
      userNotifier.addUser(
        user.copyWith(
          favorites: user.favorites
              .where((fav) => fav.song_id != songId)
              .toList(),
        ),
      );
    }

    _ref.invalidate(getFavSongsProvider);
    return AsyncValue.data(isFavorited);
  }
}
