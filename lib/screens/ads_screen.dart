import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Core/Constant/app_color.dart';
import '../provider/ads_provider.dart';

class AdScreen extends StatefulWidget {
  const AdScreen({super.key});

  @override
  State<AdScreen> createState() => _AdScreenState();
}

class _AdScreenState extends State<AdScreen> {
  VideoPlayerController? _videoController;
  AudioPlayer? _audioPlayer;
  Timer? _adTimer;
  bool isClosing = false;
  int secondsRemaining = 5;

  Duration _currentPosition = Duration.zero;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _loadAd();
    _startAutoShuffle();
  }

  void _startCountdown() async {
    while (secondsRemaining > 0 && mounted) {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() {
        secondsRemaining--;
      });
    }

    if (mounted && !isClosing) {
      _closeAd();
    }
  }

  @override
  void dispose() {
    _adTimer?.cancel();
    _videoController?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  void _closeAd() {
    if (isClosing) return;
    isClosing = true;
    Navigator.of(context).pop(); // return to the app and continue next song
  }

  void _startAutoShuffle() {
    _adTimer?.cancel();
    _adTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _loadAd();
    });
  }

  Future<void> _loadAd() async {
    final adProvider = Provider.of<AdProvider>(context, listen: false);
    await adProvider.fetchUserAd(context);
    final ad = adProvider.currentAd;

    if (ad != null) {
      _setupAdPlayer(ad.type, ad.mediaUrl, ad.duration);
    }
  }

  void _setupAdPlayer(String type, String url, int durationSeconds) async {
    _audioPlayer?.stop();
    _videoController?.pause();

    _audioPlayer?.dispose();
    _videoController?.dispose();

    setState(() {
      _currentPosition = Duration.zero;
      _isPlaying = false;
    });

    if (type == 'video') {
      _videoController = VideoPlayerController.network(url)
        ..initialize().then((_) {
          setState(() {
            _videoController!.play();
            _isPlaying = true;
          });
          _videoController!.addListener(() {
            setState(() {
              _currentPosition = _videoController!.value.position;
            });

          });
        });
    } else if (type == 'audio') {
      _audioPlayer = AudioPlayer();
      await _audioPlayer!.setUrl(url);
      _audioPlayer!.play();
      setState(() {
        _isPlaying = true;
      });
      _audioPlayer!.positionStream.listen((position) {
        setState(() {
          _currentPosition = position;
        });
      });
    } else if (type == 'coverImage') {
      setState(() {
        _currentPosition = Duration.zero;
        _isPlaying = true;
      });
    }
  }

  Future<void> _openLink(String urlString) async {
    final url = Uri.parse(urlString);
    if (await canLaunch(url.toString())) {
      await launch(url.toString(), forceSafariVC: false, forceWebView: false);
    } else {
      debugPrint('Cannot open URL: $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    final adProvider = Provider.of<AdProvider>(context);
    final ad = adProvider.currentAd;

    final mediaHeight = MediaQuery.of(context).size.height * 0.4;

    return Scaffold(
      body: adProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ad == null
          ? const Center(child: Text('No ad available'))
          : Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColor.player_back1,
              AppColor.player_back2,
              AppColor.player_back3,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Title at top
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Text(
                  ad.title,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
              // Spacer for media
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (ad.affiliateLink.isNotEmpty) {
                      _openLink(ad.affiliateLink);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    width: double.infinity,
                    child: _buildMediaContent(ad),
                  ),
                ),
              ),
              // Controls at bottom
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _buildControls(ad),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaContent(ad) {
    if (ad.type == 'video') {
      if (_videoController != null && _videoController!.value.isInitialized) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: VideoPlayer(_videoController!),
        );
      } else {
        return const Center(child: CircularProgressIndicator());
      }
    } else if (ad.type == 'audio') {
      return const Center(
        child: Icon(Icons.audiotrack, size: 100, color: Colors.white),
      );
    } else if (ad.type == 'coverImage') {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          ad.mediaUrl,
          fit: BoxFit.cover,
        ),
      );
    }
    return const SizedBox();
  }

  Widget _buildControls(ad) {
    final duration =
    ad.duration != null ? Duration(seconds: ad.duration) : const Duration(seconds: 30);

    return Column(
      children: [
        // Slider
        Slider(
          min: 0,
          max: duration.inSeconds.toDouble(),
          value:
          _currentPosition.inSeconds.toDouble().clamp(0, duration.inSeconds.toDouble()),
          onChanged:null,
          // (value) {
          //   setState(() {
          //     _currentPosition = Duration(seconds: value.toInt());
          //   });
          //   if (ad.type == 'audio' && _audioPlayer != null) {
          //     _audioPlayer!.seek(_currentPosition);
          //   } else if (ad.type == 'video' && _videoController != null) {
          //     _videoController!.seekTo(_currentPosition);
          //   }
          // },
          activeColor: Colors.white,
          inactiveColor: Colors.white38,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDuration(_currentPosition),
                  style: const TextStyle(color: Colors.white)),
              Text(_formatDuration(duration), style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.skip_previous, color: Colors.white38),
              onPressed: null,
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white, size: 36),
              onPressed: () {
                if (ad.type == 'audio' && _audioPlayer != null) {
                  if (_isPlaying) {
                    _audioPlayer!.pause();
                  } else {
                    _audioPlayer!.play();
                  }
                } else if (ad.type == 'video' && _videoController != null) {
                  if (_isPlaying) {
                    _videoController!.pause();
                  } else {
                    _videoController!.play();
                  }
                }
                setState(() {
                  _isPlaying = !_isPlaying;
                });
              },
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: const Icon(Icons.skip_next, color: Colors.white38),
              onPressed: null,
            ),
          ],
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
