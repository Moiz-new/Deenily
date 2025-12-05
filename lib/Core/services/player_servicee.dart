import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/now_playing_model.dart';

class PlayerServicee {
  static final PlayerServicee _instance = PlayerServicee._internal();

  factory PlayerServicee() => _instance;

  PlayerServicee._internal() {
    _fullyInitialize();
  }

  Future<void> _fullyInitialize() async {
    await init();
    await _init(); // initialize ONCE only
  }

  final AudioPlayer audioPlayer = AudioPlayer();
  List<NowPlayingSong> _playlist = [];

  bool _isDisposed = false;
  bool _initialized = false;
  int _songsPlayedCount = 0;

  Future<void> Function()? onAdTrigger;
  StreamSubscription? _playbackSubscription;

  // -------------------- INIT (Called ONCE) --------------------

  Future<void> init() async {
    if (_initialized) return;
    await audioPlayer.setVolume(1.0);
    _initialized = true;
  }

  Future<void> _init() async {
    if (_isDisposed) return;

    try {
      final session = await AudioSession.instance;
      await session
          .configure(const AudioSessionConfiguration.music())
          .timeout(const Duration(seconds: 5));

      // LISTENER CREATED ONLY ONCE
      _playbackSubscription = audioPlayer.playbackEventStream.listen((
        playerState,
      ) async {
        if (_isDisposed) return;

        if (playerState.processingState == ProcessingState.completed) {
          _songsPlayedCount++;

          if (_songsPlayedCount % 3 == 0 && onAdTrigger != null) {
            try {
              await onAdTrigger!();
            } catch (_) {}
          }

          await _playNextInternal();
        }
      }, onError: (err) => debugPrint("⚠️ playback error: $err"));

      debugPrint("🎧 PlayerService initialized");
    } catch (e) {
      debugPrint("❌ Error initializing player: $e");
    }
  }

  // -------------------- INTERNAL NEXT HANDLER --------------------

  Future<void> _playNextInternal() async {
    if (_isDisposed) return;

    try {
      if (audioPlayer.hasNext) {
        await audioPlayer.seekToNext();
        await audioPlayer.play();
      } else {
        await audioPlayer.stop();
      }
    } catch (e) {
      debugPrint("⚠️ Next error: $e");
    }
  }

  // -------------------- STREAMS --------------------

  Stream<PlayerState> get playerStateStream => audioPlayer.playerStateStream;

  Stream<Duration> get positionStream => audioPlayer.positionStream;

  Stream<Duration?> get durationStream => audioPlayer.durationStream;

  Stream<int?> get currentIndexStream => audioPlayer.currentIndexStream;

  List<NowPlayingSong> get getSongs => List.unmodifiable(_playlist);

  int get currentIndex => audioPlayer.currentIndex ?? -1;

  NowPlayingSong? get currentSong =>
      currentIndex >= 0 && currentIndex < _playlist.length
          ? _playlist[currentIndex]
          : null;

  // -------------------- SAFE LOAD SOURCE --------------------

  Future<void> safeLoadSource(AudioSource src) async {
    try {
      await audioPlayer.setAudioSource(src);

      await audioPlayer.processingStateStream.firstWhere(
        (s) => s == ProcessingState.ready || s == ProcessingState.buffering,
      );
    } catch (e) {
      debugPrint("❌ setAudioSource failed, retrying…");
      await audioPlayer.setAudioSource(src);
    }
  }

  // -------------------- SET PLAYLIST --------------------

  Future<void> setPlaylist(
    List<NowPlayingSong> songs, {
    int startIndex = 0,
  }) async {
    if (_isDisposed || songs.isEmpty) return;

    await init(); // ⭐ first-time fix

    try {
      _playlist = List.from(songs);

      final sources =
          songs.map((s) {
            return AudioSource.uri(
              Uri.parse(s.audioUrl),
              tag: MediaItem(
                id: s.id,
                album: s.artists,
                title: s.title,
                artUri: Uri.tryParse(s.coverImage),
              ),
            );
          }).toList();

      final concat = ConcatenatingAudioSource(children: sources);

      await safeLoadSource(concat);

      // SEEK TO SONG
      await audioPlayer.seek(
        Duration.zero,
        index: startIndex.clamp(0, songs.length - 1),
      );

      // START PLAYBACK
      await audioPlayer.play();

      debugPrint("🎶 Playlist loaded: ${songs.length} songs");
    } catch (e) {
      debugPrint("❌ Playlist error: $e");
    }
  }

  // -------------------- PLAYBACK CONTROL --------------------

  Future<void> playSong(int index) async {
    if (_playlist.isEmpty || _isDisposed) return;

    try {
      await audioPlayer.seek(Duration.zero, index: index);
      await audioPlayer.play();
      await increaseSongView(_playlist[index].id);
      print("id-------${_playlist[index].id} ");

    } catch (e) {
      debugPrint("⚠️ playSong error: $e");
    }
  }

  Future<void> togglePlayPause() async {
    if (_isDisposed) return;

    try {
      audioPlayer.playing
          ? await audioPlayer.pause()
          : await audioPlayer.play();
    } catch (e) {
      debugPrint("⚠️ toggle error: $e");
    }
  }

  Future<void> next({List<NowPlayingSong>? queue}) async {
    if (_isDisposed) return;

    try {
      if (queue != null) {
        await _replacePlaylistIfNeeded(queue, moveNext: true);
      } else if (audioPlayer.hasNext) {
        await audioPlayer.seekToNext();
        await audioPlayer.play();
      }
    } catch (e) {
      debugPrint("⚠️ next error: $e");
    }
  }

  Future<void> previous({List<NowPlayingSong>? queue}) async {
    if (_isDisposed) return;

    try {
      if (queue != null) {
        await _replacePlaylistIfNeeded(queue, moveNext: false);
      } else if (audioPlayer.hasPrevious) {
        await audioPlayer.seekToPrevious();
        await audioPlayer.play();
      } else {
        // restart song
        await audioPlayer.seek(Duration.zero);
        await audioPlayer.play();
      }
    } catch (e) {
      debugPrint("⚠️ previous error: $e");
    }
  }

  // -------------------- REPLACE PLAYLIST (SHUFFLE / ETC) --------------------

  Future<void> _replacePlaylistIfNeeded(
    List<NowPlayingSong> newList, {
    bool moveNext = true,
  }) async {
    if (_isDisposed) return;

    try {
      final currentId = currentSong?.id;

      bool isDifferent =
          _playlist.map((s) => s.id).join() != newList.map((s) => s.id).join();

      if (isDifferent) {
        _playlist = List.from(newList);

        final sources =
            newList.map((s) {
              return AudioSource.uri(
                Uri.parse(s.audioUrl),
                tag: MediaItem(
                  id: s.id,
                  title: s.title,
                  album: s.artists,
                  artUri: Uri.tryParse(s.coverImage),
                ),
              );
            }).toList();

        final concat = ConcatenatingAudioSource(children: sources);

        int newIndex = newList.indexWhere((s) => s.id == currentId);
        if (newIndex < 0) newIndex = 0;

        if (moveNext) newIndex += 1;
        if (newIndex >= newList.length) newIndex = newList.length - 1;

        await audioPlayer.setAudioSource(concat, initialIndex: newIndex);
        await audioPlayer.play();
      } else {
        moveNext
            ? await audioPlayer.seekToNext()
            : await audioPlayer.seekToPrevious();
        await audioPlayer.play();
      }
    } catch (e) {
      debugPrint("⚠️ replace playlist error: $e");
    }
  }

  // -------------------- DISPOSE --------------------

  void dispose() {
    if (_isDisposed) return;

    debugPrint("🧹 PlayerService dispose()");
    _isDisposed = true;

    _playbackSubscription?.cancel();
    audioPlayer.stop();
    audioPlayer.dispose();
  }

  Future<void> resume() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.play();
    } catch (e) {
      debugPrint('⚠️ Error resuming: $e');
    }
  }

  Future<void> pause() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.pause();
    } catch (e) {
      debugPrint('⚠️ Error pausing: $e');
    }
  }

  Future<void> stopAndDisposeCompletely() async {
    debugPrint('💥 stopAndDisposeCompletely() called.');
    try {
      await audioPlayer.stop();
      await AudioService.stop(); // 🔥 ensures background notification is removed
      await audioPlayer.dispose();
      _isDisposed = true;
      await _playbackSubscription?.cancel();
      debugPrint('🛑 PlayerService fully stopped and disposed');
    } catch (e) {
      debugPrint('⚠️ Error stopping audio completely: $e');
    }
  }

  Future<void> stopAndDisposeOnAppClose() async {
    if (_isDisposed) return;
    try {
      debugPrint('🧹 Cleaning up PlayerServicee on app close...');
      await audioPlayer.stop();
      await audioPlayer.dispose();
      _isDisposed = true;
      await _playbackSubscription?.cancel();
      debugPrint('✅ Player fully stopped & disposed (app close)');
    } catch (e) {
      debugPrint('⚠️ Error disposing on app close: $e');
    }
  }

  Future<void> increaseSongView(String songId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');

      final url = Uri.parse("https://api.deenily.com/api/song/$songId/view");

      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        debugPrint("📈 View updated for song $songId");
      } else {
        debugPrint("⚠️ Failed to update view: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("❌ Error updating view count: $e");
    }
  }

}
