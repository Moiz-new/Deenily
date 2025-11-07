import 'dart:async';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:deenily/provider/app_state_provider.daet.dart';
import 'package:just_audio/just_audio.dart';
import '../Core/services/player_servicee.dart';
import '../provider/NewAdProvider.dart';
import '../widget/AdPlayerWidget.dart';
import 'package:provider/provider.dart';

class AudioPlayerController {
  final BuildContext context;
  final PlayerServicee playerService;
  final VoidCallback onStateChanged;

  bool _isProcessingAd = false;
  bool _isDisposed = false;
  bool _isShuffle = false;
  LoopMode _loopMode = LoopMode.off;
  int _currentIndex = 0;
  bool _wasManualSkip = false;
  bool _songCompletionHandled = false;

  StreamSubscription<int?>? _indexSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<bool>? _shuffleSub;
  StreamSubscription<LoopMode>? _loopSub;
  StreamSubscription<Duration>? _positionSub;

  bool get isProcessingAd => _isProcessingAd;

  bool get isShuffle => _isShuffle;

  LoopMode get loopMode => _loopMode;

  int get currentIndex => _currentIndex;

  AudioPlayerController({
    required this.context,
    required this.playerService,
    required this.onStateChanged,
  });

  Future<void> initialize() async {
    _currentIndex = playerService.audioPlayer.currentIndex ?? 0;
    _isShuffle = playerService.audioPlayer.shuffleModeEnabled;
    _loopMode = playerService.audioPlayer.loopMode;
    _setupListeners();
  }

  void _setupListeners() {
    _indexSub?.cancel();
    _stateSub?.cancel();
    _shuffleSub?.cancel();
    _loopSub?.cancel();
    _positionSub?.cancel();

    _indexSub = playerService.currentIndexStream.listen((index) {
      if (_isDisposed) return;
      if (index != null && index != _currentIndex) {
        _currentIndex = index;
        // Reset completion flag when song changes
        _songCompletionHandled = false;
        onStateChanged();
      }
    });

    _positionSub = playerService.positionStream.listen((position) {
      if (_isDisposed || _songCompletionHandled) return;

      final duration = playerService.audioPlayer.duration;
      if (duration != null && duration.inSeconds > 0) {
        // Check if we're within 1 second of the end
        final remainingSeconds = duration.inSeconds - position.inSeconds;

        if (remainingSeconds <= 1 && remainingSeconds >= 0 && !_wasManualSkip) {
          // Song reached the end naturally (not skipped)
          _songCompletionHandled = true;
          _handleCompleteSongPlay();
        }
      }
    });

    _stateSub = playerService.playerStateStream.listen((state) {
      if (_isDisposed || _songCompletionHandled) return;

      if (state.processingState == ProcessingState.completed &&
          !_wasManualSkip) {
        _songCompletionHandled = true;
        _handleCompleteSongPlay();
      }
    });

    _shuffleSub = playerService.audioPlayer.shuffleModeEnabledStream.listen((
        enabled,
        ) {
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

    final adProvider = context.read<AdProvider>();
    adProvider.incrementCompletePlayCount();

    debugPrint(
      '✓ Complete play detected! Count: ${adProvider.completePlayCount}/3',
    );

    // Check if we should show ad after 3 complete plays
    if (adProvider.completePlayCount >= 3) {
      debugPrint('🎬 Triggering ad after 3 complete plays');
      final appState = context.read<AuthStateProvider>();

      // Reset flag before processing ad
      _wasManualSkip = false;

      _processAdFlowAsync(adProvider, appState, isFromCompletion: true);
      return;
    }

    // Reset manual skip flag and move to next song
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

    final adProvider = context.read<AdProvider>();
    final appState = context.read<AuthStateProvider>();

    // Mark as manual skip
    _wasManualSkip = true;
    _songCompletionHandled = true; // Prevent double counting

    adProvider.incrementSkipCount();

    debugPrint('⏭ Manual skip detected! Count: ${adProvider.skipCount}/3');

    if (adProvider.skipCount >= 3) {
      debugPrint('🎬 Triggering ad after 3 skips');
      _processAdFlowAsync(adProvider, appState, isFromCompletion: false);
    } else {
      await playerService.next();
    }
  }

  int _previousCount = 0;
  int get previousCount => _previousCount;





  Future<void> handlePreviousClick() async {
    if (_isProcessingAd || _isDisposed) return;

    final songs = playerService.getSongs;
    if (songs.isEmpty) return;

    final adProvider = context.read<AdProvider>();
    final appState = context.read<AuthStateProvider>();

    // Mark as manual previous
    _wasManualSkip = true;
    _songCompletionHandled = true; // Prevent double counting

    adProvider.incrementPreviousCount();
    debugPrint('⏮ Manual previous detected! Count: ${adProvider.previousCount}/5');

    if (adProvider.previousCount >= 5) {
      debugPrint('🎬 Triggering ad after 5 previous clicks');
      _processAdFlowAsync(adProvider, appState, isFromCompletion: false);
      adProvider.resetPreviousCount(); // Reset after showing ad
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




  void _processAdFlowAsync(
      AdProvider adProvider,
      AuthStateProvider appState, {
        required bool isFromCompletion,
      }) {
    if (_isDisposed) return;
    _isProcessingAd = true;
    onStateChanged();

    Future.microtask(() async {
      try {
        await playerService.pause().timeout(
          const Duration(seconds: 2),
          onTimeout: () {},
        );

        final jwtToken = appState.jwtToken ?? '';
        if (jwtToken.isEmpty) {
          debugPrint('❌ No JWT token available');
          _proceedWithoutAd(adProvider, isFromCompletion);
          return;
        }

        debugPrint('📡 Fetching ad...');
        final success = await adProvider
            .fetchAd(jwtToken)
            .timeout(const Duration(seconds: 5), onTimeout: () => false);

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

  Future<void> _showAdPlayerAsync(
      AdProvider adProvider,
      bool isFromCompletion,
      ) async {
    if (_isDisposed || !context.mounted) return;

    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (ctx) {
            return AdPlayerWidget(
              ad: adProvider.currentAd!,
              onAdComplete: () {
                if (!_isDisposed && ctx.mounted) {
                  Navigator.of(ctx).pop();

                  // Reset appropriate counter based on trigger source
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

                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (!_isDisposed) playerService.next();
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

  void _proceedWithoutAd(AdProvider adProvider, bool isFromCompletion) {
    if (_isDisposed) return;

    // Reset appropriate counter based on trigger source
    if (isFromCompletion) {
      adProvider.resetCompletePlayCount();
    } else {
      adProvider.resetSkipCount();
    }

    _isProcessingAd = false;
    _wasManualSkip = false;
    _songCompletionHandled = false;
    onStateChanged();

    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_isDisposed) playerService.next();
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