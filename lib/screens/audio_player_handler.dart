// lib/Core/services/audio_player_handler.dart
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../models/songs_model.dart';

class AudioPlayerHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  List<Song> _playlist = [];

  AudioPlayerHandler() {
    // Listen to current index changes and update MediaItem
    _player.currentIndexStream.listen((index) {
      if (index != null && index < _playlist.length) {
        final song = _playlist[index];
        mediaItem.add(
          MediaItem(
            id: song.audioUrl, // <-- use the actual audio property from your model
            album: 'Album',    // You can replace with real album if available
            title: song.title,
            artist: song.artists,
            artUri: Uri.parse(song.coverImage),
          ),
        );
      }
    });

    // Listen to playback changes and update playbackState
    _player.playbackEventStream.listen((event) {
      playbackState.add(playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (_player.playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        playing: _player.playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        processingState: {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[_player.processingState]!,
      ));
    });
  }

  /// Set a new playlist and optionally start at a given index
  Future<void> setPlaylist(List<Song> songs, {int startIndex = 0}) async {
    _playlist = songs;

    final audioSources = songs
        .map((s) => AudioSource.uri(Uri.parse(s.audioUrl))) // <-- match your Song model
        .toList();

    await _player.setAudioSource(
      ConcatenatingAudioSource(children: audioSources),
      initialIndex: startIndex,
    );

    play();
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> skipToNext() => _player.seekToNext();

  @override
  Future<void> skipToPrevious() => _player.seekToPrevious();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    return super.stop();
  }

  /// Optional: get current song
  Song? get currentSong {
    final index = _player.currentIndex;
    if (index != null && index < _playlist.length) {
      return _playlist[index];
    }
    return null;
  }
}
