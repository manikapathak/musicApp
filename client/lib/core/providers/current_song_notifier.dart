import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:spotify_clone/features/home/models/song_model.dart';
import 'package:spotify_clone/features/home/repositories/home_local_repository.dart';

final currentSongNotifierProvider =
    StateNotifierProvider<CurrentSongNotifier, SongModel?>((ref) {
  return CurrentSongNotifier(ref.watch(homeLocalRepositoryProvider));
});

class CurrentSongNotifier extends StateNotifier<SongModel?> {
  CurrentSongNotifier(this._homeLocalRepository) : super(null);

  final HomeLocalRepository _homeLocalRepository;
  AudioPlayer? audioPlayer;
  bool isPlaying = false;

  Future<void> updateSong(SongModel song) async {
    await audioPlayer?.stop();
    await audioPlayer?.dispose();
    audioPlayer = AudioPlayer();

    final audioSource = AudioSource.uri(
      Uri.parse(song.song_url),
      tag: MediaItem(
        id: song.id,
        title: song.song_name,
        artist: song.artist,
        artUri: Uri.parse(song.thumbnail_url),
      ),
    );
    await audioPlayer!.setAudioSource(audioSource);

    audioPlayer!.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        audioPlayer!.seek(Duration.zero);
        audioPlayer!.pause();
        isPlaying = false;
        state = state?.copyWith(hex_code: state?.hex_code);
      }
    });

    await _homeLocalRepository.uploadLocalSong(song);
    audioPlayer!.play();
    isPlaying = true;
    state = song;
  }

  void playPause() {
    if (isPlaying) {
      audioPlayer?.pause();
    } else {
      audioPlayer?.play();
    }
    isPlaying = !isPlaying;
    state = state?.copyWith(hex_code: state?.hex_code);
  }

  void seek(double val) {
    final duration = audioPlayer?.duration;
    if (duration == null) {
      return;
    }
    audioPlayer?.seek(
      Duration(milliseconds: (val * duration.inMilliseconds).toInt()),
    );
  }

  @override
  void dispose() {
    audioPlayer?.dispose();
    super.dispose();
  }
}
