// // lib/Core/services/audioplayer_service.dart
// import 'dart:async';
// import 'package:just_audio/just_audio.dart';
// import '../../models/songs_model.dart';
//
// /// A lightweight service that wraps just_audio and exposes the methods
// /// the rest of the app (provider + UI) expects.
// class PlayerService {
//   final AudioPlayer audioPlayer;
//
//   /// Loaded playlist
//   List<Song> _playlist = [];
//
//   /// Internal current index (kept in sync with audioPlayer.currentIndexStream)
//   int _currentIndex = 0;
//
//   // Subscriptions to cancel when disposing service
//   late final StreamSubscription<int?> _indexSub;
//
//   PlayerService({AudioPlayer? player}) : audioPlayer = player ?? AudioPlayer() {
//     // keep _currentIndex in sync
//     _indexSub = audioPlayer.currentIndexStream.listen((index) {
//       if (index != null) {
//         _currentIndex = index;
//       }
//     });
//   }
//
//   // -------------------- Streams & Accessors --------------------
//   Stream<Duration> get positionStream => audioPlayer.positionStream;
//   Stream<PlayerState> get playerStateStream => audioPlayer.playerStateStream;
//   Stream<int?> get currentIndexStream => audioPlayer.currentIndexStream;
//
//   /// Get current AudioPlayer instance
//   AudioPlayer get getAudioPlayer => audioPlayer;
//
//   /// Get loaded playlist
//   List<Song> get getSongs => List.unmodifiable(_playlist);
//
//   /// Current index in playlist
//   int get currentIndex => _currentIndex;
//
//   /// Currently playing song (nullable if none)
//   Song? get currentSong {
//     if (_playlist.isEmpty) return null;
//     final idx = (_currentIndex >= 0 && _currentIndex < _playlist.length)
//         ? _currentIndex
//         : 0;
//     return _playlist[idx];
//   }
//
//   // -------------------- Core Controls --------------------
//
//   /// Replace the current playlist with [newSongs] and optionally start at [startIndex].
//   Future<void> setPlaylist(List<Song> newSongs, {int startIndex = 0}) async {
//     if (newSongs.isEmpty) return;
//
//     _playlist = List<Song>.from(newSongs);
//     _currentIndex = startIndex.clamp(0, _playlist.length - 1);
//
//     try {
//       final audioSources = _playlist
//           .map((s) => AudioSource.uri(Uri.parse(s.audioUrl)))
//           .toList();
//
//       final playlistSource = ConcatenatingAudioSource(children: audioSources);
//
//       // stop current playback and set new source
//       await audioPlayer.stop();
//       await audioPlayer.setAudioSource(playlistSource, initialIndex: _currentIndex);
//     } catch (e, st) {
//       // print('PlayerService.setPlaylist error: $e\n$st');
//     }
//   }
//
//   /// Play the song at [index] in the current playlist.
//   Future<void> playSong(int index) async {
//     if (_playlist.isEmpty) return;
//     final safeIndex = index.clamp(0, _playlist.length - 1);
//
//     try {
//       // if no audioSource, build from playlist
//       if (audioPlayer.audioSource == null) {
//         await setPlaylist(_playlist, startIndex: safeIndex);
//         await audioPlayer.play();
//         return;
//       }
//
//       // if different index, seek to it
//       if ((audioPlayer.currentIndex ?? _currentIndex) != safeIndex) {
//         await audioPlayer.seek(Duration.zero, index: safeIndex);
//       }
//
//       // ensure playback
//       if (!audioPlayer.playing) {
//         await audioPlayer.play();
//       }
//     } catch (e) {
//       // print('playSong error: $e');
//     }
//   }
//
//   /// Play/resume current song
//   Future<void> play() async {
//     try {
//       await audioPlayer.play();
//     } catch (e) {
//       // print('play error: $e');
//     }
//   }
//
//   /// Pause current song
//   Future<void> pause() async {
//     try {
//       await audioPlayer.pause();
//     } catch (e) {
//       // print('pause error: $e');
//     }
//   }
//
//   /// Toggle play/pause
//   Future<void> togglePlayPause() async {
//     try {
//       if (audioPlayer.playing) {
//         await audioPlayer.pause();
//       } else {
//         await audioPlayer.play();
//       }
//     } catch (e) {
//       // print('togglePlayPause error: $e');
//     }
//   }
//
//   /// Play next song in playlist
//   Future<void> next() async {
//     try {
//       await audioPlayer.seekToNext();
//     } catch (e) {
//       // print('next error: $e');
//     }
//   }
//
//   /// Play previous song in playlist
//   Future<void> previous() async {
//     try {
//       await audioPlayer.seekToPrevious();
//     } catch (e) {
//       // print('previous error: $e');
//     }
//   }
//
//   /// Dispose the service
//   Future<void> dispose() async {
//     await _indexSub.cancel();
//     try {
//       await audioPlayer.dispose();
//     } catch (_) {}
//   }
// }
