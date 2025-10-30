import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import '../../models/now_playing_model.dart';

class PlayerServicee {
  final AudioPlayer audioPlayer = AudioPlayer();
  List<NowPlayingSong> _playlist = [];

  int _songsPlayedCount = 0;
  Future<void> Function()? onAdTrigger;
  bool _isInitialized = false;
  bool _isDisposed = false;
  StreamSubscription? _playbackSubscription;

  PlayerServicee() {
    // Initialize asynchronously
    Future.microtask(() => _init());
  }

  Future<void> _init() async {
    if (_isDisposed) return;

    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music()).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint('Audio session config timeout');
        },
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
                  debugPrint('Ad trigger failed: $e');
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
          debugPrint('Playback stream error: $error');
        },
      );

      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing PlayerServicee: $e');
    }
  }

  Future<void> stopAndClear() async {
    try {
      await audioPlayer.stop();
      await audioPlayer.setAudioSource(ConcatenatingAudioSource(children: []));
    } catch (e) {
      debugPrint('Error stopping player: $e');
    }
  }


  // Internal helper to move to next (without ad handling)
  Future<void> _playNextInternal() async {
    if (_isDisposed) return;

    try {
      if (audioPlayer.hasNext) {
        await audioPlayer.seekToNext().timeout(
          const Duration(seconds: 3),
          onTimeout: () {
            debugPrint('Seek to next timeout');
          },
        );
        await audioPlayer.play();
      } else {
        // end of playlist - optionally stop or loop
        await audioPlayer.stop();
      }
    } catch (e) {
      debugPrint('Error in _playNextInternal: $e');
    }
  }

  // -------------------- Streams for UI --------------------
  Stream<PlayerState> get playerStateStream => audioPlayer.playerStateStream;
  Stream<Duration> get positionStream => audioPlayer.positionStream;
  Stream<Duration?> get durationStream => audioPlayer.durationStream;
  Stream<int?> get currentIndexStream => audioPlayer.currentIndexStream;
  Stream<SequenceState?> get sequenceStateStream =>
      audioPlayer.sequenceStateStream;

  // -------------------- Playlist Info --------------------
  List<NowPlayingSong> get getSongs => List.unmodifiable(_playlist);
  int get currentIndex => audioPlayer.currentIndex ?? -1;

  NowPlayingSong? get currentSong {
    final idx = currentIndex;
    if (idx >= 0 && idx < _playlist.length) return _playlist[idx];
    return null;
  }

  // -------------------- Playlist / Song Management --------------------
  Future<void> setPlaylist(
      List<NowPlayingSong> songs, {
        int startIndex = 0,
      }) async {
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

      await audioPlayer
          .setAudioSource(
        concat,
        initialIndex: startIndex.clamp(0, songs.length - 1),
        initialPosition: Duration.zero,
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('Set audio source timeout');
          throw TimeoutException('Audio source loading timeout');
        },
      );
    } catch (e) {
      debugPrint('Error setting playlist: $e');
      rethrow;
    }
  }

  Future<void> playSong(int index) async {
    if (_isDisposed || _playlist.isEmpty) return;
    if (index < 0 || index >= _playlist.length) return;

    try {
      await audioPlayer.seek(Duration.zero, index: index).timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('Seek timeout');
        },
      );
      await audioPlayer.play();
    } catch (e) {
      debugPrint('Error playing song: $e');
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
      debugPrint('Error toggling play/pause: $e');
    }
  }

  // Pause & resume helpers
  Future<void> pause() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.pause();
    } catch (e) {
      debugPrint('Error pausing: $e');
    }
  }

  Future<void> resume() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.play();
    } catch (e) {
      debugPrint('Error resuming: $e');
    }
  }

  Future<void> stop() async {
    if (_isDisposed) return;
    try {
      await audioPlayer.stop();
    } catch (e) {
      debugPrint('Error stopping: $e');
    }
  }

  // -------------------- Next / Previous with Queue Support --------------------
  Future<void> next({List<NowPlayingSong>? queue}) async {
    if (_isDisposed) return;

    try {
      if (queue != null) {
        await _replacePlaylistIfNeeded(queue, moveNext: true);
      } else if (audioPlayer.hasNext) {
        await audioPlayer.seekToNext().timeout(
          const Duration(seconds: 3),
          onTimeout: () {
            debugPrint('Next song timeout');
          },
        );
        await audioPlayer.play();
      }
    } catch (e) {
      debugPrint('Error in next: $e');
    }
  }

  Future<void> previous({List<NowPlayingSong>? queue}) async {
    if (_isDisposed) return;

    try {
      if (queue != null) {
        await _replacePlaylistIfNeeded(queue, moveNext: false);
      } else if (audioPlayer.hasPrevious) {
        await audioPlayer.seekToPrevious().timeout(
          const Duration(seconds: 3),
          onTimeout: () {
            debugPrint('Previous song timeout');
          },
        );
        await audioPlayer.play();
      } else {
        await audioPlayer.seek(Duration.zero);
        await audioPlayer.play();
      }
    } catch (e) {
      debugPrint('Error in previous: $e');
    }
  }

  Future<void> _replacePlaylistIfNeeded(
      List<NowPlayingSong> newList, {
        bool moveNext = true,
      }) async {
    if (_isDisposed) return;

    try {
      final current = currentSong;
      final currentId = current?.id;

      // If playlist changed, rebuild audio source
      if (_playlist.map((s) => s.id).join() != newList.map((s) => s.id).join()) {
        _playlist = List.from(newList);

        final audioSources = newList
            .map(
              (s) => AudioSource.uri(
            Uri.parse(s.audioUrl),
            tag: MediaItem(
              id: s.id,
              album: s.artists,
              title: s.title,
              artUri: Uri.tryParse(s.coverImage),
            ),
          ),
        )
            .toList();

        final concat = ConcatenatingAudioSource(children: audioSources);

        int newIndex = _playlist.indexWhere((s) => s.id == currentId);
        if (newIndex < 0) newIndex = 0;

        if (moveNext) newIndex += 1;
        if (newIndex >= _playlist.length) newIndex = _playlist.length - 1;

        await audioPlayer
            .setAudioSource(concat, initialIndex: newIndex)
            .timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            debugPrint('Replace playlist timeout');
          },
        );
      } else {
        // same playlist, just move
        if (moveNext) {
          if (audioPlayer.hasNext) await audioPlayer.seekToNext();
        } else {
          if (audioPlayer.hasPrevious) {
            await audioPlayer.seekToPrevious();
          } else {
            await audioPlayer.seek(Duration.zero);
          }
        }
      }
    } catch (e) {
      debugPrint('Error replacing playlist: $e');
    }
  }

  // -------------------- Replace Playlist Keeping Current --------------------
  Future<void> replacePlaylistKeepingIndex(
      List<NowPlayingSong> newList,
      ) async {
    if (_isDisposed) return;

    try {
      final current = currentSong;
      final currentId = current?.id;

      _playlist = List.from(newList);

      final audioSources = newList
          .map(
            (s) => AudioSource.uri(
          Uri.parse(s.audioUrl),
          tag: MediaItem(
            id: s.id,
            album: s.artists,
            title: s.title,
            artUri: Uri.tryParse(s.coverImage),
          ),
        ),
      )
          .toList();

      final concat = ConcatenatingAudioSource(children: audioSources);

      final newIndex = _playlist.indexWhere((s) => s.id == currentId);
      await audioPlayer
          .setAudioSource(
        concat,
        initialIndex: newIndex < 0 ? 0 : newIndex,
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('Replace playlist keeping index timeout');
        },
      );
    } catch (e) {
      debugPrint('Error replacing playlist keeping index: $e');
    }
  }

  void dispose() {
    _isDisposed = true;
    _playbackSubscription?.cancel();
    audioPlayer.dispose();
  }
}