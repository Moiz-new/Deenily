import 'package:deenily/provider/FavoritesStateProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../AudioPlayerController.dart';
import '../Core/Constant/app_color.dart';
import '../provider/app_state_provider.daet.dart';
import '../Core/Constant/favortie_button_service.dart';

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({Key? key}) : super(key: key);

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  late AudioPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Defer initialization to prevent blocking the main thread
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeController();
    });
  }

  void _initializeController() {
    if (!mounted) return;

    final appState = context.read<PlayerStateProvider>();

    _controller = AudioPlayerController(
      context: context,
      playerService: appState.playerServicee,
      onStateChanged: () {
        if (mounted) setState(() {});
      },
    );

    _controller.initialize();

    setState(() {
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return _buildLoadingScreen();
    }

    return Consumer<FavoritesStateProvider>(
      builder: (context, appState, _) {
        final songs = _controller.playerService.getSongs;

        if (songs.isEmpty) {
          return _buildEmptyScreen();
        }

        final currentSong = songs[_controller.currentIndex];
        final isFav = appState.isFavorite(currentSong.id);
        final hasNextSong = _controller.canSkipToNext();

        return _buildPlayerScreen(currentSong, isFav, hasNextSong);
      },
    );
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      backgroundColor: AppColor.player_back1,
      body: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildEmptyScreen() {
    return Scaffold(
      backgroundColor: AppColor.player_back1,
      appBar: _buildAppBar(),
      body: const Center(
        child: Text(
          'No song loaded',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildPlayerScreen(dynamic currentSong, bool isFav, bool hasNextSong) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Container(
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
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildAlbumArt(currentSong),
                const SizedBox(height: 20),
                _buildSongInfo(currentSong),
                const SizedBox(height: 10),
                _buildProgressBar(),
                const SizedBox(height: 10),
                _buildPlaybackControls(hasNextSong),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: IconButton(
        onPressed: () {
          if (mounted) Navigator.pop(context);
        },
        icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
      ),
      title: const Text(
        'Now Playing',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      centerTitle: true,
      backgroundColor: AppColor.player_back1,
      elevation: 0,
    );
  }

  Widget _buildAlbumArt(dynamic currentSong) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 1,
        child: Hero(
          tag: 'album_art_${currentSong.id}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _AlbumArtImage(imageUrl: currentSong.coverImage),
          ),
        ),
      ),
    );
  }

  Widget _buildSongInfo(dynamic currentSong) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currentSong.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                currentSong.artists,
                style: const TextStyle(color: Colors.white70, fontSize: 18),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        FavoriteButton(songId: currentSong.id),
      ],
    );
  }

  Widget _buildProgressBar() {
    return StreamBuilder<Duration>(
      stream: _controller.playerService.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration =
            _controller.playerService.audioPlayer.duration ?? Duration.zero;

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3.0,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 6.0,
                ),
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: 12.0,
                ),
              ),
              child: Slider(
                value: position.inSeconds.toDouble().clamp(
                  0.0,
                  duration.inSeconds > 0 ? duration.inSeconds.toDouble() : 1.0,
                ),
                min: 0,
                max: duration.inSeconds > 0 ? duration.inSeconds.toDouble() : 1,
                onChanged: (value) {
                  _controller.playerService.audioPlayer.seek(
                    Duration(seconds: value.toInt()),
                  );
                },
                activeColor: Colors.white,
                inactiveColor: Colors.white38,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _controller.formatDuration(position),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  Text(
                    _controller.formatDuration(duration),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlaybackControls(bool hasNextSong) {
    return StreamBuilder<PlayerState>(
      stream: _controller.playerService.playerStateStream,
      builder: (context, snapshot) {
        final isPlaying = snapshot.data?.playing ?? false;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Shuffle
            _ControlButton(
              icon: Icons.shuffle,
              size: 30,
              color: _controller.isShuffle ? Colors.blue : Colors.white,
              onPressed: _controller.toggleShuffle,
            ),

            // Previous
            _ControlButton(
              icon: Icons.skip_previous,
              size: 40,
              color: Colors.white,
              onPressed:
                  !_controller.isProcessingAd
                      ? _controller.handlePreviousClick
                      : null,
              isLoading: _controller.isProcessingAd,
            ),

            // Play/Pause
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColor.grey_button,
              ),
              child: IconButton(
                icon: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 40,
                ),
                color: Colors.white,
                onPressed: _controller.playerService.togglePlayPause,
              ),
            ),

            // Next
            _ControlButton(
              icon: Icons.skip_next,

              size: 40,
              color: hasNextSong ? Colors.white : Colors.white38,
              onPressed:
                  (hasNextSong && !_controller.isProcessingAd)
                      ? _controller.handleNextClick
                      : null,
              isLoading: _controller.isProcessingAd,
            ),

            // Loop
            _ControlButton(
              icon:
                  _controller.loopMode == LoopMode.one
                      ? Icons.repeat_one
                      : Icons.repeat,
              size: 30,
              color:
                  _controller.loopMode == LoopMode.off
                      ? Colors.white
                      : Colors.blue,
              onPressed: _controller.cycleLoopMode,
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _controller.dispose();
    }
    super.dispose();
  }
}

// Separate widget for album art to optimize image loading
class _AlbumArtImage extends StatelessWidget {
  final String imageUrl;

  const _AlbumArtImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      cacheWidth: 800,
      // Reduce memory usage
      cacheHeight: 800,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[800],
          child: const Icon(Icons.music_note, size: 100, color: Colors.white54),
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
}

// Separate widget for control buttons to optimize rebuilds
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;
  final VoidCallback? onPressed;
  final bool isLoading;

  const _ControlButton({
    required this.icon,
    required this.size,
    required this.color,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon:
          isLoading
              ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              )
              : Icon(icon, size: size),
      color: color,
      onPressed: onPressed,
    );
  }
}
