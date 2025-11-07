import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import '../../models/now_playing_model.dart';

class PlayerServicee {
  static final PlayerServicee _instance = PlayerServicee._internal();
  factory PlayerServicee() => _instance;
  PlayerServicee._internal() {
    Future.microtask(() => _init());
  }

  final AudioPlayer audioPlayer = AudioPlayer();
  List<NowPlayingSong> _playlist = [];

  int _songsPlayedCount = 0;
  Future<void> Function()? onAdTrigger;
  bool _isInitialized = false;
  bool _isDisposed = false;
  StreamSubscription? _playbackSubscription;

  // PlayerServicee() {
  //   Future.microtask(() => _init());
  // }

  // -------------------- INIT --------------------
  Future<void> _init() async {
    if (_isDisposed) return;

    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music()).timeout(
        const Duration(seconds: 5),
        onTimeout: () => debugPrint('⚠️ Audio session config timeout'),
      );

      _playbackSubscription = audioPlayer.playbackEventStream.listen(
            (playerState) async {
          if (_isDisposed) return;

          if (playerState.processingState == ProcessingState.completed) {
            _songsPlayedCount++;

            if (_songsPlayedCount % 3 == 0) {
              if (onAdTrigger != null) {
                try {
                  await onAdTrigger!();
                } catch (e) {
                  debugPrint('⚠️ Ad trigger failed: $e');
                  await _playNextInternal();
                }
              } else {
                await _playNextInternal();
              }
            } else {
              await _playNextInternal();
            }
          }
        },
        onError: (error) {
          debugPrint('⚠️ Playback stream error: $error');
        },
      );

      _isInitialized = true;
      debugPrint('🎧 PlayerServicee initialized');
    } catch (e) {
      debugPrint('❌ Error initializing PlayerServicee: $e');
    }
  }

  // -------------------- STOP & CLEAR --------------------
  Future<void> stopAndClear() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.stop();
      await audioPlayer.setAudioSource(ConcatenatingAudioSource(children: []));
      debugPrint('🛑 Player stopped and cleared');
    } catch (e) {
      debugPrint('⚠️ Error stopping player: $e');
    }
  }

  // -------------------- STOP WHEN APP CLOSES --------------------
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

  // -------------------- PLAYBACK CONTROL --------------------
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
      debugPrint('⚠️ Error in _playNextInternal: $e');
    }
  }

  Stream<PlayerState> get playerStateStream => audioPlayer.playerStateStream;
  Stream<Duration> get positionStream => audioPlayer.positionStream;
  Stream<Duration?> get durationStream => audioPlayer.durationStream;
  Stream<int?> get currentIndexStream => audioPlayer.currentIndexStream;
  Stream<SequenceState?> get sequenceStateStream => audioPlayer.sequenceStateStream;

  List<NowPlayingSong> get getSongs => List.unmodifiable(_playlist);
  int get currentIndex => audioPlayer.currentIndex ?? -1;

  NowPlayingSong? get currentSong {
    final idx = currentIndex;
    if (idx >= 0 && idx < _playlist.length) return _playlist[idx];
    return null;
  }

  // -------------------- PLAYLIST SETUP --------------------
  Future<void>  setPlaylist(List<NowPlayingSong> songs, {int startIndex = 0}) async {
    if (_isDisposed || songs.isEmpty) return;

    try {
      _playlist = List.from(songs);
      final audioSources = songs.map((s) {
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

      final concat = ConcatenatingAudioSource(children: audioSources);

      await audioPlayer.setAudioSource(
        concat,
        initialIndex: startIndex.clamp(0, songs.length - 1),
        initialPosition: Duration.zero,
      );

      debugPrint('🎶 Playlist loaded with ${songs.length} songs');
    } catch (e) {
      debugPrint('❌ Error setting playlist: $e');
    }
  }

  // -------------------- SONG CONTROLS --------------------
  Future<void> playSong(int index) async {
    if (_isDisposed || _playlist.isEmpty) return;
    if (index < 0 || index >= _playlist.length) return;

    try {
      await audioPlayer.seek(Duration.zero, index: index);
      await audioPlayer.play();
    } catch (e) {
      debugPrint('⚠️ Error playing song: $e');
    }
  }

  Future<void> togglePlayPause() async {
    if (_isDisposed) return;

    try {
      if (audioPlayer.playing) {
        await audioPlayer.pause();
      } else {
        await audioPlayer.play();
      }
    } catch (e) {
      debugPrint('⚠️ Error toggling play/pause: $e');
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

  Future<void> resume() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.play();
    } catch (e) {
      debugPrint('⚠️ Error resuming: $e');
    }
  }

  Future<void> stop() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.stop();
    } catch (e) {
      debugPrint('⚠️ Error stopping: $e');
    }
  }

  // -------------------- NEXT / PREVIOUS --------------------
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
      debugPrint('⚠️ Error in next: $e');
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
        await audioPlayer.seek(Duration.zero);
        await audioPlayer.play();
      }
    } catch (e) {
      debugPrint('⚠️ Error in previous: $e');
    }
  }

  // -------------------- PLAYLIST REPLACEMENT --------------------
  Future<void> _replacePlaylistIfNeeded(List<NowPlayingSong> newList, {bool moveNext = true}) async {
    if (_isDisposed) return;
    try {
      final current = currentSong;
      final currentId = current?.id;

      if (_playlist.map((s) => s.id).join() != newList.map((s) => s.id).join()) {
        _playlist = List.from(newList);

        final audioSources = newList.map((s) {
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

        final concat = ConcatenatingAudioSource(children: audioSources);
        int newIndex = _playlist.indexWhere((s) => s.id == currentId);
        if (newIndex < 0) newIndex = 0;

        if (moveNext) newIndex += 1;
        if (newIndex >= _playlist.length) newIndex = _playlist.length - 1;

        await audioPlayer.setAudioSource(concat, initialIndex: newIndex);
      } else {
        if (moveNext && audioPlayer.hasNext) {
          await audioPlayer.seekToNext();
        } else if (!moveNext && audioPlayer.hasPrevious) {
          await audioPlayer.seekToPrevious();
        } else {
          await audioPlayer.seek(Duration.zero);
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error replacing playlist: $e');
    }
  }

  // -------------------- DISPOSE --------------------
  void dispose() {

    if (_isDisposed) return;
    debugPrint('🧹 PlayerServicee dispose() called');
    _isDisposed = true;
    _playbackSubscription?.cancel();
    audioPlayer.stop();
    audioPlayer.dispose();
  }

  Future<void> stopAndDisposeCompletely() async {
    try {
      await audioPlayer.stop();
      await AudioService.stop(); // 🔥 ensures background notification is removed
      await audioPlayer.dispose();
      debugPrint('🛑 PlayerService fully stopped and disposed');
    } catch (e) {
      debugPrint('⚠️ Error stopping audio completely: $e');
    }
  }


  Future<void> stopAndDisposeForLogout() async {
    if (_isDisposed) return;

    try {
      // Stop immediately
      await audioPlayer.stop();

      // Cancel subscriptions
      await _playbackSubscription?.cancel();

      // Dispose the player
      await audioPlayer.dispose();

      _isDisposed = true;

      debugPrint('🛑 PlayerService fully stopped (logout)');
    } catch (e) {
      debugPrint('⚠️ Error stopping player for logout: $e');
    }
  }

  Future<void> stopImmediately() async {
    if (_isDisposed) return;

    // Stop playback immediately
    audioPlayer.stop();
    await _playbackSubscription?.cancel();

    // Dispose player
    await audioPlayer.dispose();
    _isDisposed = true;

    debugPrint('🛑 Audio stopped immediately (logout)');
  }


}
