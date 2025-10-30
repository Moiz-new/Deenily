import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/provider/albums_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../AudioPlayerController.dart';
import '../../Core/Constant/app_color.dart';
import '../../models/albums_model.dart';
import '../../provider/PlayerStateProvider.dart';
import '../../provider/app_state_provider.daet.dart';
import '../../screens/mini_player.dart';
import 'package:deenily/l10n/app_localizations.dart';

class AlbumsSongsScreen extends StatefulWidget {
  const AlbumsSongsScreen({super.key});

  @override
  State<AlbumsSongsScreen> createState() => _AlbumsSongsScreenState();
}

class _AlbumsSongsScreenState extends State<AlbumsSongsScreen> {
  @override
  Widget build(BuildContext context) {
    final albumProvider = context.watch<AlbumsProvider>();
    final album = albumProvider.selectedAlbum;

    if (album == null) {
      return const Scaffold(
        body: Center(child: ColorChangingLoader()),
      );
    }

    final songs = album.songs;
    final appState = context.read<PlayerStateProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColor.backgound_u,
        title: Text(
          AppLocalizations.of(context)!.albumsong,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColor.backgound_u,
              AppColor.backgound_l,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Album Header ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    // Album Cover Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        album.coverImage ?? 'https://via.placeholder.com/80',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Album Title & Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            album.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'All songs: ${album.songs.length}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- Songs List ---
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: songs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final song = songs[index];
                  final isPlaying = appState.currentNowPlaying?.id == song.id;

                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        song.coverImage ?? 'https://via.placeholder.com/50',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.music_note),
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: isPlaying ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      song.artists.map((e) => e.artistname).join(', '),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: isPlaying
                        ? const Icon(Icons.play_arrow, color: Colors.green)
                        : null,
                    onTap: () async {
                      // --- Play selected song from album ---
                      await appState.setAlbumPlaylist(album.songs, startIndex: index);
                      await appState.playSong(index);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
