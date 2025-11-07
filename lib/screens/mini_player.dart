// lib/widgets/mini_player.dart
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../Core/Constant/app_color.dart';
import '../provider/app_state_provider.daet.dart';
import 'audioplayer_screen.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<PlayerStateProvider>();
    final playerService = appState.playerServicee;
    final audioPlayer = playerService.audioPlayer;

    return StreamBuilder<PlayerState>(
      stream: audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final state = snapshot.data;
        final playing = state?.playing ?? false;

        // Hide mini player if conditions not met
        if (!appState.showMiniPlayer ||
            audioPlayer.audioSource == null ||
            state == null ||
            state.processingState == ProcessingState.idle ||
            playerService.getSongs.isEmpty) {
          return const SizedBox.shrink();
        }

        final currentIndex = audioPlayer.currentIndex ?? 0;

        // Ensure index is within bounds
        if (currentIndex >= playerService.getSongs.length) {
          return const SizedBox.shrink();
        }

        final currentSong = playerService.getSongs[currentIndex];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AudioPlayerScreen()),
            );
          },
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              color: AppColor.bottom_bar.withOpacity(0.9),
              border: const Border(
                top: BorderSide(color: Colors.white24, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    currentSong.coverImage,
                    height: 60,
                    width: 60,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Container(
                          height: 60,
                          width: 60,
                          color: Colors.grey,
                          child: const Icon(
                            Icons.music_note,
                            color: Colors.white,
                          ),
                        ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentSong.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentSong.artists,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    playing ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () => playerService.togglePlayPause(),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.skip_next,
                    color: Colors.white,
                    size: 28,
                  ),
                  onPressed: () => playerService.next(),
                ),
                const SizedBox(width: 5),
              ],
            ),
          ),
        );
      },
    );
  }
}
