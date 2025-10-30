import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/models/artist_model.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/app_state_provider.daet.dart';
import 'package:deenily/provider/artists_provider.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../Core/Constant/app_color.dart';
import '../../../Core/Constant/followunfollow_artist_button_service.dart';

class ArtistSongsScreen extends StatefulWidget {
  final Artist artist;

  const ArtistSongsScreen({super.key, required this.artist});

  @override
  State<ArtistSongsScreen> createState() => _ArtistSongsScreenState();
}

class _ArtistSongsScreenState extends State<ArtistSongsScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = context.read<AuthStateProvider>();
    final player = context.read<PlayerStateProvider>();
    final currentArtist = context.watch<ArtistsProvider>().getArtistById(
      widget.artist.id,
    );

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
          AppLocalizations.of(context)!.artistsong,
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
            colors: [AppColor.backgound_u, AppColor.backgound_l],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Artist Header ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      // Artist Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          currentArtist!.profileImage ??
                              'https://via.placeholder.com/80',
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => const Icon(Icons.person),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Artist Name & Info + Follow Button
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    currentArtist.artistname,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                // Follow Button
                                FollowButton(
                                  artistId: currentArtist.id,
                                  userToken: appState.jwtToken,
                                  isFollowed: currentArtist.isFollowed,
                                  onFollowToggle: (newState) {
                                    setState(() {
                                      currentArtist.isFollowed = newState;
                                    });
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'All songs: ${currentArtist.songs.length}',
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
            ),

            // --- Songs List ---
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: currentArtist.songs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final song = currentArtist.songs[index];
                  final currentSong = player.currentNowPlaying;
                  final isPlaying = currentSong?.id == song.id;

                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        song.coverImage ?? 'https://via.placeholder.com/50',
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (_, __, ___) => const Icon(Icons.music_note),
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight:
                            isPlaying ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      song.artists.map((e) => e.artistname).join(', '),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing:
                        isPlaying
                            ? const Icon(Icons.play_arrow, color: Colors.green)
                            : null,
                    onTap: () async {
                      await player.setArtistPlaylist(
                        currentArtist.songs,
                        startIndex: index,
                      );
                      await player.playSong(index);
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
