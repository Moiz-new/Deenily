// import 'dart:async';
// import 'package:deenily/provider/AuthStateProvider.dart';
// import 'package:flutter/material.dart';
// import 'package:just_audio/just_audio.dart';
// import '../Core/services/player_servicee.dart';
// import '../provider/NewAdProvider.dart';
// import '../widget/AdPlayerWidget.dart';
// import 'package:provider/provider.dart';
//
// class AudioPlayerController {
//   final BuildContext context;
//   final PlayerServicee playerService;
//   final VoidCallback onStateChanged;
//
//   bool _isProcessingAd = false;
//   bool _isDisposed = false;
//   bool _isShuffle = false;
//   LoopMode _loopMode = LoopMode.off;
//   int _currentIndex = 0;
//   bool _wasManualSkip = false;
//   bool _songCompletionHandled = false;
//
//   StreamSubscription<int?>? _indexSub;
//   StreamSubscription<PlayerState>? _stateSub;
//   StreamSubscription<bool>? _shuffleSub;
//   StreamSubscription<LoopMode>? _loopSub;
//   StreamSubscription<Duration>? _positionSub;
//
//   bool get isProcessingAd => _isProcessingAd;
//
//   bool get isShuffle => _isShuffle;
//
//   LoopMode get loopMode => _loopMode;
//
//   int get currentIndex => _currentIndex;
//
//   AudioPlayerController({
//     required this.context,
//     required this.playerService,
//     required this.onStateChanged,
//   });
//
//   Future<void> initialize() async {
//     _currentIndex = playerService.audioPlayer.currentIndex ?? 0;
//     _isShuffle = playerService.audioPlayer.shuffleModeEnabled;
//     _loopMode = playerService.audioPlayer.loopMode;
//     _setupListeners();
//   }
//
//   void _setupListeners() {
//     _indexSub?.cancel();
//     _stateSub?.cancel();
//     _shuffleSub?.cancel();
//     _loopSub?.cancel();
//     _positionSub?.cancel();
//
//     _indexSub = playerService.currentIndexStream.listen((index) {
//       if (_isDisposed) return;
//       if (index != null && index != _currentIndex) {
//         _currentIndex = index;
//         // Reset completion flag when song changes
//         _songCompletionHandled = false;
//         onStateChanged();
//       }
//     });
//
//     _positionSub = playerService.positionStream.listen((position) {
//       if (_isDisposed || _songCompletionHandled) return;
//
//       final duration = playerService.audioPlayer.duration;
//       if (duration != null && duration.inSeconds > 0) {
//         // Check if we're within 1 second of the end
//         final remainingSeconds = duration.inSeconds - position.inSeconds;
//
//         if (remainingSeconds <= 1 && remainingSeconds >= 0 && !_wasManualSkip) {
//           // Song reached the end naturally (not skipped)
//           _songCompletionHandled = true;
//           _handleCompleteSongPlay();
//         }
//       }
//     });
//
//     _stateSub = playerService.playerStateStream.listen((state) {
//       if (_isDisposed || _songCompletionHandled) return;
//
//       if (state.processingState == ProcessingState.completed &&
//           !_wasManualSkip) {
//         _songCompletionHandled = true;
//         _handleCompleteSongPlay();
//       }
//     });
//
//     _shuffleSub = playerService.audioPlayer.shuffleModeEnabledStream.listen((
//         enabled,
//         ) {
//       if (_isDisposed) return;
//       _isShuffle = enabled;
//       onStateChanged();
//     });
//
//     _loopSub = playerService.audioPlayer.loopModeStream.listen((mode) {
//       if (_isDisposed) return;
//       _loopMode = mode;
//       onStateChanged();
//     });
//   }
//
//   void _handleCompleteSongPlay() {
//     if (_isDisposed) return;
//
//     final adProvider = context.read<AdProvider>();
//     adProvider.incrementCompletePlayCount();
//
//     debugPrint(
//       '✓ Complete play detected! Count: ${adProvider.completePlayCount}/3',
//     );
//
//     // Check if we should show ad after 3 complete plays
//     if (adProvider.completePlayCount >= 3) {
//       debugPrint('🎬 Triggering ad after 3 complete plays');
//       final appState = context.read<AuthStateProvider>();
//
//       // Reset flag before processing ad
//       _wasManualSkip = false;
//
//       _processAdFlowAsync(adProvider, appState, isFromCompletion: true);
//       return;
//     }
//
//     // Reset manual skip flag and move to next song
//     _wasManualSkip = false;
//
//     Future.microtask(() {
//       if (!_isDisposed) playerService.next();
//     });
//   }
//
//   Future<void> handleNextClick() async {
//     if (_isProcessingAd || _isDisposed) return;
//     final songs = playerService.getSongs;
//     if (songs.isEmpty) return;
//
//     if (!canSkipToNext()) {
//       await playerService.next();
//       return;
//     }
//
//     final adProvider = context.read<AdProvider>();
//     final appState = context.read<AuthStateProvider>();
//
//     // Mark as manual skip
//     _wasManualSkip = true;
//     _songCompletionHandled = true; // Prevent double counting
//
//     adProvider.incrementSkipCount();
//
//     debugPrint('⏭ Manual skip detected! Count: ${adProvider.skipCount}/3');
//
//     if (adProvider.skipCount >= 3) {
//       debugPrint('🎬 Triggering ad after 3 skips');
//       _processAdFlowAsync(adProvider, appState, isFromCompletion: false);
//     } else {
//       await playerService.next();
//     }
//   }
//
//   int _previousCount = 0;
//   int get previousCount => _previousCount;
//
//
//
//
//
//   Future<void> handlePreviousClick() async {
//     if (_isProcessingAd || _isDisposed) return;
//
//     final songs = playerService.getSongs;
//     if (songs.isEmpty) return;
//
//     final adProvider = context.read<AdProvider>();
//     final appState = context.read<AuthStateProvider>();
//
//     // Mark as manual previous
//     _wasManualSkip = true;
//     _songCompletionHandled = true; // Prevent double counting
//
//     adProvider.incrementPreviousCount();
//     debugPrint('⏮ Manual previous detected! Count: ${adProvider.previousCount}/5');
//
//     if (adProvider.previousCount >= 5) {
//       debugPrint('🎬 Triggering ad after 5 previous clicks');
//       _processAdFlowAsync(adProvider, appState, isFromCompletion: false);
//       adProvider.resetPreviousCount(); // Reset after showing ad
//       return;
//     }
//
//     try {
//       final audioPlayer = playerService.audioPlayer;
//
//       if (audioPlayer.hasPrevious) {
//         await audioPlayer.seekToPrevious().timeout(
//           const Duration(seconds: 3),
//           onTimeout: () {
//             debugPrint('Previous song timeout');
//           },
//         );
//         await audioPlayer.play();
//       } else {
//         await audioPlayer.seek(Duration.zero);
//         await audioPlayer.play();
//       }
//     } catch (e) {
//       debugPrint('Error in handlePreviousClick: $e');
//     }
//   }
//
//
//
//
//   void _processAdFlowAsync(
//       AdProvider adProvider,
//       AuthStateProvider appState, {
//         required bool isFromCompletion,
//       }) {
//     if (_isDisposed) return;
//     _isProcessingAd = true;
//     onStateChanged();
//
//     Future.microtask(() async {
//       try {
//         await playerService.pause().timeout(
//           const Duration(seconds: 2),
//           onTimeout: () {},
//         );
//
//         final jwtToken = appState.jwtToken;
//         if (jwtToken.isEmpty) {
//           debugPrint('❌ No JWT token available');
//           _proceedWithoutAd(adProvider, isFromCompletion);
//           return;
//         }
//
//         debugPrint('📡 Fetching ad...');
//         final success = await adProvider
//             .fetchAd(jwtToken)
//             .timeout(const Duration(seconds: 5), onTimeout: () => false);
//
//         if (_isDisposed) return;
//
//         if (success && adProvider.currentAd != null) {
//           debugPrint('✅ Ad fetched successfully');
//           await _showAdPlayerAsync(adProvider, isFromCompletion);
//         } else {
//           debugPrint('❌ Failed to fetch ad');
//           _proceedWithoutAd(adProvider, isFromCompletion);
//         }
//       } catch (e) {
//         debugPrint('❌ Error in ad flow: $e');
//         _proceedWithoutAd(adProvider, isFromCompletion);
//       }
//     });
//   }
//
//   Future<void> _showAdPlayerAsync(
//       AdProvider adProvider,
//       bool isFromCompletion,
//       ) async {
//     if (_isDisposed || !context.mounted) return;
//
//     try {
//       await Navigator.of(context).push(
//         MaterialPageRoute(
//           builder: (ctx) {
//             return AdPlayerWidget(
//               ad: adProvider.currentAd!,
//               onAdComplete: () {
//                 if (!_isDisposed && ctx.mounted) {
//                   Navigator.of(ctx).pop();
//
//                   // Reset appropriate counter based on trigger source
//                   if (isFromCompletion) {
//                     debugPrint('🔄 Resetting complete play count');
//                     adProvider.resetCompletePlayCount();
//                   } else {
//                     debugPrint('🔄 Resetting skip count');
//                     adProvider.resetSkipCount();
//                   }
//
//                   adProvider.clearAd();
//
//                   // Reset flags
//                   _wasManualSkip = false;
//                   _songCompletionHandled = false;
//
//                   Future.delayed(const Duration(milliseconds: 300), () {
//                     if (!_isDisposed) playerService.next();
//                   });
//                 }
//                 _isProcessingAd = false;
//                 onStateChanged();
//               },
//             );
//           },
//         ),
//       );
//     } catch (e) {
//       debugPrint('❌ Error showing ad player: $e');
//       _proceedWithoutAd(adProvider, isFromCompletion);
//     }
//   }
//
//   void _proceedWithoutAd(AdProvider adProvider, bool isFromCompletion) {
//     if (_isDisposed) return;
//
//     // Reset appropriate counter based on trigger source
//     if (isFromCompletion) {
//       adProvider.resetCompletePlayCount();
//     } else {
//       adProvider.resetSkipCount();
//     }
//
//     _isProcessingAd = false;
//     _wasManualSkip = false;
//     _songCompletionHandled = false;
//     onStateChanged();
//
//     Future.delayed(const Duration(milliseconds: 100), () {
//       if (!_isDisposed) playerService.next();
//     });
//   }
//
//   bool canSkipToNext() {
//     final songs = playerService.getSongs;
//     if (songs.isEmpty) return false;
//     if (_isShuffle) return true;
//     if (_loopMode == LoopMode.all || _loopMode == LoopMode.one) return true;
//     return _currentIndex < songs.length - 1;
//   }
//
//   Future<void> toggleShuffle() async {
//     await playerService.audioPlayer.setShuffleModeEnabled(!_isShuffle);
//   }
//
//   Future<void> cycleLoopMode() async {
//     if (_loopMode == LoopMode.off) {
//       await playerService.audioPlayer.setLoopMode(LoopMode.all);
//     } else if (_loopMode == LoopMode.all) {
//       await playerService.audioPlayer.setLoopMode(LoopMode.one);
//     } else {
//       await playerService.audioPlayer.setLoopMode(LoopMode.off);
//     }
//   }
//
//   String formatDuration(Duration? duration) {
//     if (duration == null) return '--:--';
//     String twoDigits(int n) => n.toString().padLeft(2, '0');
//     return '${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}';
//   }
//
//   void dispose() {
//     _isDisposed = true;
//     _indexSub?.cancel();
//     _stateSub?.cancel();
//     _shuffleSub?.cancel();
//     _loopSub?.cancel();
//     _positionSub?.cancel();
//   }
// }



import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../Core/services/player_servicee.dart';
import '../provider/NewAdProvider.dart';
import '../widget/AdPlayerWidget.dart';
import 'package:provider/provider.dart';
import '../provider/AuthStateProvider.dart';

class AudioPlayerController {
  final BuildContext context;
  final PlayerServicee playerService;
  final VoidCallback onStateChanged;

  bool _isProcessingAd = false;
  bool _isDisposed = false;
  bool _isShuffle = false;
  LoopMode _loopMode = LoopMode.off;
  int _currentIndex = 0;

  /// Prevents counting manual skip as completion
  bool _wasManualSkip = false;

  /// Prevents double completion handling
  bool _songCompletionHandled = false;

  StreamSubscription<int?>? _indexSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<bool>? _shuffleSub;
  StreamSubscription<LoopMode>? _loopSub;
  StreamSubscription<Duration>? _positionSub;

  AudioPlayerController({
    required this.context,
    required this.playerService,
    required this.onStateChanged,
  });

  bool get isProcessingAd => _isProcessingAd;
  bool get isShuffle => _isShuffle;
  LoopMode get loopMode => _loopMode;
  int get currentIndex => _currentIndex;

  Future<void> initialize() async {
    if (_isDisposed) return;
    _currentIndex = playerService.audioPlayer.currentIndex ?? 0;
    _isShuffle = playerService.audioPlayer.shuffleModeEnabled;
    _loopMode = playerService.audioPlayer.loopMode;
    _setupListeners();
  }

  void _setupListeners() {
    // cancel old subscriptions
    _indexSub?.cancel();
    _stateSub?.cancel();
    _shuffleSub?.cancel();
    _loopSub?.cancel();
    _positionSub?.cancel();

    _indexSub = playerService.currentIndexStream.listen((index) {
      if (_isDisposed) return;
      if (index != null && index != _currentIndex) {
        _currentIndex = index;
        _songCompletionHandled = false; // reset when track changes
        onStateChanged();
      }
    });

    // Position stream used to detect near-end finishing
    _positionSub = playerService.positionStream.listen((position) {
      if (_isDisposed || _songCompletionHandled) return;

      final duration = playerService.audioPlayer.duration;
      if (duration != null && duration.inSeconds > 0) {
        final remainingSeconds = duration.inSeconds - position.inSeconds;
        if (remainingSeconds <= 1 && remainingSeconds >= 0 && !_wasManualSkip) {
          _songCompletionHandled = true;
          _handleCompleteSongPlay();
        }
      }
    });

    _stateSub = playerService.playerStateStream.listen((state) {
      if (_isDisposed || _songCompletionHandled) return;

      if (state.processingState == ProcessingState.completed && !_wasManualSkip) {
        _songCompletionHandled = true;
        _handleCompleteSongPlay();
      }
    });

    _shuffleSub = playerService.audioPlayer.shuffleModeEnabledStream.listen((enabled) {
      if (_isDisposed) return;
      _isShuffle = enabled;
      onStateChanged();
    });

    _loopSub = playerService.audioPlayer.loopModeStream.listen((mode) {
      if (_isDisposed) return;
      _loopMode = mode;
      onStateChanged();
    });
  }

  void _handleCompleteSongPlay() {
    if (_isDisposed) return;

    final adProvider = context.read<NewAdProvider>();
    adProvider.incrementCompletePlayCount();

    debugPrint('✓ Complete play detected! Count: ${adProvider.completePlayCount}/3');

    if (adProvider.completePlayCount >= 3) {
      debugPrint('🎬 Triggering ad after 3 complete plays');
      // Reset manual skip flag before processing ad
      _wasManualSkip = false;
      _processAdFlowAsync(adProvider, context.read<AuthStateProvider>(), isFromCompletion: true);
      return;
    }

    // If not showing ad, move to next
    _wasManualSkip = false;
    Future.microtask(() {
      if (!_isDisposed) playerService.next();
    });
  }

  Future<void> handleNextClick() async {
    if (_isProcessingAd || _isDisposed) return;
    final songs = playerService.getSongs;
    if (songs.isEmpty) return;

    if (!canSkipToNext()) {
      await playerService.next();
      return;
    }

    final adProvider = context.read<NewAdProvider>();
    final appState = context.read<AuthStateProvider>();

    // Mark as manual skip
    _wasManualSkip = true;
    _songCompletionHandled = true; // prevent double counting
    adProvider.incrementSkipCount();

    debugPrint('⏭ Manual skip detected! Count: ${adProvider.skipCount}/3');

    if (adProvider.skipCount >= 3) {
      debugPrint('🎬 Triggering ad after 3 skips');
      _processAdFlowAsync(adProvider, appState, isFromCompletion: false);
    } else {
      await playerService.next();
    }
  }

  Future<void> handlePreviousClick() async {
    if (_isProcessingAd || _isDisposed) return;

    final songs = playerService.getSongs;
    if (songs.isEmpty) return;

    final adProvider = context.read<NewAdProvider>();
    final appState = context.read<AuthStateProvider>();

    // Mark as manual previous
    _wasManualSkip = true;
    _songCompletionHandled = true;
    adProvider.incrementPreviousCount();
    debugPrint('⏮ Manual previous detected! Count: ${adProvider.previousCount}/5');

    if (adProvider.previousCount >= 5) {
      debugPrint('🎬 Triggering ad after 5 previous clicks');
      _processAdFlowAsync(adProvider, appState, isFromCompletion: false);
      adProvider.resetPreviousCount();
      return;
    }

    try {
      final audioPlayer = playerService.audioPlayer;

      if (audioPlayer.hasPrevious) {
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
      debugPrint('Error in handlePreviousClick: $e');
    }
  }

  /// Main ad flow. Ensures player is fully stopped & muted before opening ad.
  void _processAdFlowAsync(
      NewAdProvider adProvider,
      AuthStateProvider appState, {
        required bool isFromCompletion,
      }) {
    if (_isDisposed) return;

    // If already processing an ad, bail out
    if (_isProcessingAd) return;

    _isProcessingAd = true;
    onStateChanged();

    Future.microtask(() async {
      try {
        // Try to pause first (graceful) but then force stop & mute to prevent overlap.
        try {
          await playerService.pause().timeout(const Duration(seconds: 2), onTimeout: () {});
        } catch (_) {
          // ignore
        }

        // Force stop (ensures stream doesn't keep playing; just_audio may buffer/play if only paused)
        try {
          await playerService.audioPlayer.stop().timeout(const Duration(seconds: 2), onTimeout: () {});
        } catch (_) {
          // ignore
        }

        // Lower volume to 0 as a safety (some platforms might briefly continue audio)
        try {
          await playerService.audioPlayer.setVolume(0);
        } catch (_) {}

        // If no token available, proceed without ad
        final jwtToken = appState.jwtToken;
        if (jwtToken.isEmpty) {
          debugPrint('❌ No JWT token available');
          _proceedWithoutAd(adProvider, isFromCompletion);
          return;
        }

        debugPrint('📡 Fetching ad...');
        final success = await adProvider.fetchAd(jwtToken).timeout(
          const Duration(seconds: 5),
          onTimeout: () => false,
        );

        if (_isDisposed) return;

        if (success && adProvider.currentAd != null) {
          debugPrint('✅ Ad fetched successfully');
          await _showAdPlayerAsync(adProvider, isFromCompletion);
        } else {
          debugPrint('❌ Failed to fetch ad');
          _proceedWithoutAd(adProvider, isFromCompletion);
        }
      } catch (e) {
        debugPrint('❌ Error in ad flow: $e');
        _proceedWithoutAd(adProvider, isFromCompletion);
      }
    });
  }

  Future<void> _showAdPlayerAsync(NewAdProvider adProvider, bool isFromCompletion) async {
    if (_isDisposed || !context.mounted) return;

    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (ctx) {
            return AdPlayerWidget(
              ad: adProvider.currentAd!,
              onAdComplete: () {
                // Ensure we are on UI thread and the context still valid
                if (!_isDisposed && ctx.mounted) {
                  // Close ad screen
                  Navigator.of(ctx).pop();

                  // Reset counters appropriately
                  if (isFromCompletion) {
                    debugPrint('🔄 Resetting complete play count');
                    adProvider.resetCompletePlayCount();
                  } else {
                    debugPrint('🔄 Resetting skip count');
                    adProvider.resetSkipCount();
                  }

                  adProvider.clearAd();

                  // Reset flags
                  _wasManualSkip = false;
                  _songCompletionHandled = false;

                  // Restore volume and then move to next after short delay
                  Future.microtask(() async {
                    try {
                      await playerService.audioPlayer.setVolume(1.0);
                    } catch (_) {}
                    // small delay so player ready
                    Future.delayed(const Duration(milliseconds: 300), () {
                      if (!_isDisposed) playerService.next();
                    });
                  });
                }
                _isProcessingAd = false;
                onStateChanged();
              },
            );
          },
        ),
      );
    } catch (e) {
      debugPrint('❌ Error showing ad player: $e');
      _proceedWithoutAd(adProvider, isFromCompletion);
    }
  }

  void _proceedWithoutAd(NewAdProvider adProvider, bool isFromCompletion) {
    if (_isDisposed) return;

    // Reset appropriate counters
    if (isFromCompletion) {
      adProvider.resetCompletePlayCount();
    } else {
      adProvider.resetSkipCount();
    }

    _isProcessingAd = false;
    _wasManualSkip = false;
    _songCompletionHandled = false;
    onStateChanged();

    // Make sure volume restored (in case it was muted)
    Future.microtask(() async {
      try {
        await playerService.audioPlayer.setVolume(1.0);
      } catch (_) {}
      // Move to next track slightly after
      Future.delayed(const Duration(milliseconds: 150), () {
        if (!_isDisposed) playerService.next();
      });
    });
  }

  bool canSkipToNext() {
    final songs = playerService.getSongs;
    if (songs.isEmpty) return false;
    if (_isShuffle) return true;
    if (_loopMode == LoopMode.all || _loopMode == LoopMode.one) return true;
    return _currentIndex < songs.length - 1;
  }

  Future<void> toggleShuffle() async {
    await playerService.audioPlayer.setShuffleModeEnabled(!_isShuffle);
  }

  Future<void> cycleLoopMode() async {
    if (_loopMode == LoopMode.off) {
      await playerService.audioPlayer.setLoopMode(LoopMode.all);
    } else if (_loopMode == LoopMode.all) {
      await playerService.audioPlayer.setLoopMode(LoopMode.one);
    } else {
      await playerService.audioPlayer.setLoopMode(LoopMode.off);
    }
  }

  String formatDuration(Duration? duration) {
    if (duration == null) return '--:--';
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}';
  }

  void dispose() {
    _isDisposed = true;
    _indexSub?.cancel();
    _stateSub?.cancel();
    _shuffleSub?.cancel();
    _loopSub?.cancel();
    _positionSub?.cancel();
  }
}
