import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../Core/Constant/app_color.dart';

class MusicPlayer extends StatefulWidget {
  const MusicPlayer({super.key});

  @override
  State<MusicPlayer> createState() => _MusicPlayerState();
}

class _MusicPlayerState extends State<MusicPlayer> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  /// Example song list (replace with your mp3 urls or local assets)
  final List<Map<String, String>> _songs = [
    {
      "title": "Princess Diana",
      "artist": "Ice Spice",
      "path": "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
      "image": "assets/images/image4.png",
    },
    {
      "title": "Another Song",
      "artist": "Artist 2",
      "path": "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
      "image": "assets/images/image1.png",
    },
  ];

  int _currentIndex = 0;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();

    /// Listen to song duration
    _audioPlayer.onDurationChanged.listen((d) {
      setState(() => _duration = d);
    });

    /// Listen to song position
    _audioPlayer.onPositionChanged.listen((p) {
      setState(() => _position = p);
    });

    /// When song completes → play next
    _audioPlayer.onPlayerComplete.listen((_) {
      _playNext();
    });
  }

  Future<void> _playSong() async {
    final url = _songs[_currentIndex]["path"]!;
    await _audioPlayer.play(UrlSource(url));
    setState(() => _isPlaying = true);
  }

  Future<void> _pauseSong() async {
    await _audioPlayer.pause();
    setState(() => _isPlaying = false);
  }

  void _playNext() {
    if (_currentIndex < _songs.length - 1) {
      _currentIndex++;
    } else {
      _currentIndex = 0;
    }
    _playSong();
  }

  void _playPrevious() {
    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _songs.length - 1;
    }
    _playSong();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final song = _songs[_currentIndex];

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColor.player_back1,
              AppColor.player_back2,
              AppColor.player_back3,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                // Top bar
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                        size: 18,
                      ),
                      onPressed: () {},
                    ),
                    const Spacer(),
                    const Text(
                      "Now playing",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 30),

                /// Album Art
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    song["image"]!,
                    height: 400,
                    width: 350,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 30),
                const Spacer(),

                /// Song Info
                Padding(
                  padding: const EdgeInsets.only(right: 15, left: 15),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song["title"]!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            song["artist"]!,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.playlist_add,
                        color: Colors.white,
                        size: 28,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                //  const Spacer(),

                /// Progress Bar
                Column(
                  children: [
                    Container(
                      width: double.infinity,
                      child: Slider(
                        value: _position.inSeconds.toDouble(),
                        min: 0,
                        max: _duration.inSeconds.toDouble(),
                        onChanged: (value) async {
                          final position = Duration(seconds: value.toInt());
                          await _audioPlayer.seek(position);
                        },
                        activeColor: Colors.white,
                        inactiveColor: Colors.white24,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 15, left: 15),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(_position),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _formatDuration(_duration),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                //  const Spacer(),
                const SizedBox(height: 15),

                /// Bottom Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Icon(Icons.shuffle, color: Colors.white, size: 28),
                    IconButton(
                      icon: const Icon(
                        Icons.skip_previous,
                        color: Colors.white,
                        size: 40,
                      ),
                      onPressed: _playPrevious,
                    ),
                    GestureDetector(
                      onTap: () {
                        _isPlaying ? _pauseSong() : _playSong();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: AppColor.grey_button,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.skip_next,
                        color: Colors.white,
                        size: 40,
                      ),
                      onPressed: _playNext,
                    ),
                    const Icon(Icons.repeat, color: Colors.white, size: 28),
                  ],
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}
