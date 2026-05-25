import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:spotify_clone/features/home/models/song_model.dart';

final recentSongsBoxProvider = Provider<Box<String>>((ref) {
  throw UnimplementedError('Recent songs Hive box is initialized in main.dart');
});

final homeLocalRepositoryProvider = Provider<HomeLocalRepository>((ref) {
  return HomeLocalRepository(ref.watch(recentSongsBoxProvider));
});

class HomeLocalRepository {
  HomeLocalRepository(this._box);

  final Box<String> _box;

  Future<void> uploadLocalSong(SongModel song) async {
    await _box.put(song.id, song.toJson());
  }

  List<SongModel> loadSongs() {
    return _box.values.map(SongModel.fromJson).toList().reversed.toList();
  }
}
