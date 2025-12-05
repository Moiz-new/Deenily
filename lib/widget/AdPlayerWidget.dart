import 'dart:async';
import 'package:deenily/Core/services/player_servicee.dart';
import 'package:deenily/provider/NewAdProvider.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/NewAdModel.dart';
import '../provider/ads_provider.dart';

class AdPlayerWidget extends StatefulWidget {
  final AdModel ad;
  final VoidCallback onAdComplete;

  const AdPlayerWidget({Key? key, required this.ad, required this.onAdComplete})
    : super(key: key);

  @override
  State<AdPlayerWidget> createState() => _AdPlayerWidgetState();
}

class _AdPlayerWidgetState extends State<AdPlayerWidget> {
  AudioPlayer? _audioPlayer;
  VideoPlayerController? _videoController;
  bool _isInitialized = false;
  int _remainingSeconds = 0;
  Timer? _countdownTimer;
  bool _canSkip = false;
  bool _isCompleted = false;
  bool _isDisposed = false;
  StreamSubscription? _audioSubscription;
  bool _isLaunchingUrl = false;

  @override
  void initState() {
    super.initState();

    // 🔥 IMPORTANT: Force stop background audio (fix overlapping song issue)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final svc = context.read<PlayerServicee>();
        svc.audioPlayer.stop(); // fully stop just_audio
        svc.audioPlayer.setVolume(0); // mute as extra safety
      } catch (_) {}
    });

    _remainingSeconds = widget.ad.duration;
    _startCountdown();

    // Initialize ad content (video/audio/image)
    Future.microtask(() => _initializePlayer());
  }

  /// FIXED: Initialize player asynchronously with better error handling
  Future<void> _initializePlayer() async {
    if (_isDisposed || !mounted) return;

    try {
      if (widget.ad.hasVideo && widget.ad.video != null) {
        await _initializeVideoPlayer();
      } else if (!widget.ad.hasVideo &&
          widget.ad.hasAudio &&
          widget.ad.coverImage.isNotEmpty) {
        await _initializeAudioPlayer();
      } else if (widget.ad.hasAudio && widget.ad.audio != null) {
        await _initializeAudioPlayer();
      }

      if (mounted && !_isDisposed) {
        setState(() => _isInitialized = true);
      }
    } catch (e) {
      debugPrint('Error initializing ad player: $e');
      if (mounted && !_isDisposed) {
        setState(() => _isInitialized = true);
      }
    }
  }

  /// FIXED: Audio player with better timeout handling
  Future<void> _initializeAudioPlayer() async {
    if (_isDisposed || !mounted) return;

    try {
      _audioPlayer = AudioPlayer();
      await _audioPlayer!.setReleaseMode(ReleaseMode.stop);

      _audioSubscription = _audioPlayer!.onPlayerComplete.listen((event) {
        if (!_isCompleted && !_isDisposed && mounted) {
          _isCompleted = true;
          _onAdFinished();
        }
      });

      // FIXED: Play with shorter timeout and better error handling
      await _audioPlayer!
          .play(UrlSource(widget.ad.audio!))
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              debugPrint('Audio play timeout - continuing anyway');
            },
          );
    } catch (e) {
      debugPrint('Error playing audio: $e');
      // Don't fail - just show image
    }
  }

  /// FIXED: Video player with better initialization
  Future<void> _initializeVideoPlayer() async {
    if (_isDisposed || !mounted) return;

    try {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(widget.ad.video!),
      );

      // FIXED: Shorter timeout for initialization
      await _videoController!.initialize().timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          debugPrint('Video initialization timeout');
          throw TimeoutException('Video init timeout');
        },
      );

      if (_isDisposed || !mounted) {
        await _videoController?.dispose();
        return;
      }

      await _videoController!.setLooping(false);
      _videoController!.addListener(_videoListener);

      // FIXED: Play video asynchronously
      unawaited(_videoController!.play());
    } catch (e) {
      debugPrint('Error initializing video: $e');
      // Fallback to image
      if (mounted && !_isDisposed) {
        setState(() => _isInitialized = true);
      }
    }
  }

  void _videoListener() {
    if (_isDisposed || _videoController == null || !mounted) return;

    final position = _videoController!.value.position;
    final duration = _videoController!.value.duration;

    if (position >= duration && duration > Duration.zero && !_isCompleted) {
      _isCompleted = true;
      _onAdFinished();
    }
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isDisposed) {
        timer.cancel();
        return;
      }

      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
          if (_remainingSeconds <= widget.ad.duration - 15) {
            _canSkip = true;
          }
        });
      } else {
        timer.cancel();
        if (!_isCompleted && !_isDisposed) {
          _isCompleted = true;
          _onAdFinished();
        }
      }
    });
  }

  /// FIXED: Better completion handling
  void _onAdFinished() {
    if (!mounted || _isDisposed) return;

    _cleanup();

    // FIXED: Post frame callback to prevent ANR
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isDisposed) {
        widget.onAdComplete();
      }
    });
  }

  void _cleanup() {
    _countdownTimer?.cancel();
    _audioSubscription?.cancel();

    _audioPlayer?.stop().catchError((e) => debugPrint('Audio stop error: $e'));
    _videoController?.removeListener(_videoListener);
    _videoController?.pause().catchError(
      (e) => debugPrint('Video pause error: $e'),
    );
  }

  void _skipAd() {
    if (_canSkip && !_isCompleted && !_isDisposed && mounted) {
      _isCompleted = true;
      _onAdFinished();
    }
  }

  /// FIXED: Better URL launching with error handling
  Future<void> _launchAffiliateLink() async {
    try {
      String url = widget.ad.affiliateLink.trim();

      if (!url.startsWith('http')) {
        url = "https://$url";
      }

      final uri = Uri.parse(url);

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        debugPrint("❌ Could not launch URL");
      }
    } catch (e) {
      debugPrint("❌ URL launch error: $e");
    }
  }

  void _showLaunchError() {
    if (!mounted || _isDisposed) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Unable to open link'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => _canSkip,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Center(
              child: GestureDetector(
                onTap:
                    _isLaunchingUrl
                        ? null
                        : () async {
                          final adProvider = Provider.of<NewAdProvider>(
                            context,
                            listen: false,
                          );
                          final ad = adProvider.currentAd;

                          if (ad == null) {
                            debugPrint("❌ No ad found.");
                            return;
                          }

                          debugPrint("👆 User clicked ad media");
                          debugPrint("🆔 Ad ID: ${ad.id}");

                          setState(() => _isLaunchingUrl = true);

                          await adProvider.recordAdClick(ad.id);
                          await _launchAffiliateLink();

                          if (mounted) {
                            setState(() => _isLaunchingUrl = false);
                          }
                        },

                child: _buildMediaContent(),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '$_remainingSeconds s',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child:
                          _canSkip
                              ? ElevatedButton.icon(
                                key: const ValueKey('skip_button'),
                                onPressed: _skipAd,
                                icon: const Icon(Icons.skip_next, size: 18),
                                label: const Text('Skip'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              )
                              : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.ad.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black,
                            offset: Offset(1, 1),
                            blurRadius: 3,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed:
                          _isLaunchingUrl
                              ? null
                              : () async {
                                final adProvider = Provider.of<NewAdProvider>(
                                  context,
                                  listen: false,
                                );
                                final ad = adProvider.currentAd;

                                if (ad == null) {
                                  debugPrint("❌ No ad found.");
                                  return;
                                }

                                debugPrint("👆 User clicked Learn More");
                                debugPrint("🆔 Ad ID: ${ad.id}");

                                setState(() => _isLaunchingUrl = true);

                                await adProvider.recordAdClick(ad.id);
                                await _launchAffiliateLink();

                                setState(() => _isLaunchingUrl = false);
                              },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child:
                          _isLaunchingUrl
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : const Text(
                                'Learn More',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_isInitialized)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaContent() {
    if (widget.ad.hasVideo && _videoController != null && _isInitialized) {
      if (_videoController!.value.isInitialized) {
        return AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        );
      }
    }

    return Image.network(
      widget.ad.coverImage,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
          Icons.image_not_supported,
          size: 100,
          color: Colors.white,
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value:
                loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
            color: Colors.white,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _isCompleted = true;
    _cleanup();
    _audioPlayer?.dispose();
    _videoController?.dispose();
    super.dispose();
  }
}

// Helper to avoid awaiting
void unawaited(Future<void> future) {
  future.catchError((e) => debugPrint('Unawaited error: $e'));
}
