import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/models/artist_model.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/following_artist_provider.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../Core/Constant/app_color.dart';
import '../../../models/user_following_artists_model.dart';

class ArtistsSongScreen extends StatefulWidget {
  final FollowingArtist artist;
  final String artistId;

  const ArtistsSongScreen({
    Key? key,
    required this.artist,
    required this.artistId,
  }) : super(key: key);

  @override
  State<ArtistsSongScreen> createState() => _ArtistsSongScreenState();
}

class _ArtistsSongScreenState extends State<ArtistsSongScreen> {
  @override
  void initState() {
    super.initState();
    _loadArtistDetails();
  }

  Future<void> _loadArtistDetails() async {
    final provider = Provider.of<FollowingArtistProvider>(context, listen: false);
    final appState = Provider.of<AuthStateProvider>(context, listen: false);

    // Set the artist first to show basic info
    provider.setSelectedArtist(widget.artist);

    // Then fetch full details with songs from the new API
    await provider.fetchArtistDetails(widget.artistId, appState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColor.backgound_u, AppColor.backgound_l],
          ),
        ),
        child: Consumer<FollowingArtistProvider>(
          builder: (context, provider, _) {
            final artist = provider.selectedArtist;

            if (provider.loadingArtistDetails) {
              return const Center(child: ColorChangingLoader());
            }

            if (provider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 60, color: Colors.red),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'Error: ${provider.error}',
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadArtistDetails,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (artist == null) {
              return const Center(
                child: Text(
                  'No artist selected',
                  style: TextStyle(color: Colors.white),
                ),
              );
            }

            final songs = artist.songs ?? [];

            return Column(
              children: [
                // Artist Header Card
                Padding(
                  padding: const EdgeInsets.only(left: 15, right: 15, top: 60),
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
                            child: artist.profileImage != null &&
                                artist.profileImage!.isNotEmpty
                                ? Image.network(
                              artist.profileImage!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[300],
                                child: const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                                : Container(
                              width: 80,
                              height: 80,
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Artist Name & Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  artist.artistname ?? 'Unknown Artist',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'All songs: ${songs.length}',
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
                // Songs List
                Expanded(
                  child: songs.isEmpty
                      ? const Center(
                    child: Text(
                      'No songs available',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                      : RefreshIndicator(
                    onRefresh: _loadArtistDetails,
                    child: ListView.builder(
                      itemCount: songs.length,
                      itemBuilder: (context, index) {
                        final song = songs[index];

                        return ListTile(
                          onTap: () async {
                            try {
                              final playerState = Provider.of<PlayerStateProvider>(
                                context,
                                listen: false,
                              );

                              // Set the artist playlist using the new method
                              await playerState.setFollowingArtistPlaylist(
                                songs,
                                startIndex: index,
                              );

                              // Ensure mini player is visible
                              await playerState.setMiniPlayerVisibility(true);

                              debugPrint('Playlist set successfully, mini player visible: ${playerState.showMiniPlayer}');
                            } catch (e, stackTrace) {
                              debugPrint('Error playing song: $e');
                              debugPrint('StackTrace: $stackTrace');

                              // Show error to user
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error playing song: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundImage: song.coverImage != null &&
                                song.coverImage!.isNotEmpty
                                ? NetworkImage(song.coverImage!)
                                : null,
                            backgroundColor: Colors.grey[800],
                            child: song.coverImage == null ||
                                song.coverImage!.isEmpty
                                ? const Icon(
                              Icons.music_note,
                              color: Colors.white,
                            )
                                : null,
                          ),
                          title: Text(
                            song.title ?? 'Unknown Title',
                            style: const TextStyle(color: Colors.white),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            song.artists != null && song.artists!.isNotEmpty
                                ? song.artists!
                                .map((a) => a.artistname ?? 'Unknown')
                                .join(", ")
                                : 'Unknown Artist',
                            style: const TextStyle(color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: Consumer<PlayerStateProvider>(
        builder: (context, playerState, _) {
          debugPrint('MiniPlayer visibility: ${playerState.showMiniPlayer}');
          return playerState.showMiniPlayer
              ? const MiniPlayer()
              : const SizedBox.shrink();
        },
      ),
    );
  }

  @override
  void dispose() {
    // Optional: Clear selected artist when leaving the screen
    // Provider.of<FollowingArtistProvider>(context, listen: false).clearSelectedArtist();
    super.dispose();
  }
}