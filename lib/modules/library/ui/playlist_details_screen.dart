import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/modules/library/ui/add_song.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/searchprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../Core/Constant/app_color.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/songs_model.dart'; // <--- Ensure this model is the 'Song' model expected by PlayerStateProvider
import '../../../models/userplaylist_model.dart';
import '../../../provider/playlist_provider.dart';
import '../../../screens/audioplayer_screen.dart';
import '../../../screens/mini_player.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final String playlistId;
  final String playlistName;
  final bool autoFocus;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
    required this.playlistName,
    this.autoFocus = false,
  });

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  Set<String> selectedSongIds = {};
  bool multiSelectMode = false;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<SearchProvider>(context, listen: false);
    provider.clearSearch();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSongsWithTimeout();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPlaylistSongs();
    });
  }

  Future<void> _loadPlaylistSongs() async {
    final appState = context.read<AuthStateProvider>();
    final provider = context.read<PlaylistProvider>();

    await provider.fetchPlaylistSongs(
      playlistId: widget.playlistId,
      appState: appState,
    );
  }

  @override
  Widget build(BuildContext context) {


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
          widget.playlistName,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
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
        child: Column(
          children: [
            // Add Songs Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => AddSongScreen(
                                  playlistId: widget.playlistId,
                                ),
                          ),
                        ),
                    child: Row(
                      children: [
                        const Icon(Icons.add, color: Colors.white, size: 18),
                        const SizedBox(width: 5),
                        Text(
                          AppLocalizations.of(context)!.addsong,
                          style: const TextStyle(
                            color: AppColor.text_color,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Playlist Songs
            Expanded(
              child: Consumer<PlaylistProvider>(
                builder: (context, provider, _) {
                  if (provider.loading) {
                    return const Center(child: ColorChangingLoader());
                  }

                  final List<UserSong> songs = provider.songs;

                  if (songs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No songs in this playlist',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: songs.length,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemBuilder: (context, index) {
                      final song = songs[index];
                      final isSelected = selectedSongIds.contains(song.id);

                      return ListTile(
                        leading:
                            song.coverImage != null
                                ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    song.coverImage!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              width: 50,
                                              height: 50,
                                              color: Colors.grey,
                                              child: const Icon(
                                                Icons.music_note,
                                                color: Colors.white,
                                              ),
                                            ),
                                  ),
                                )
                                : const Icon(
                                  Icons.music_note,
                                  color: Colors.blueAccent,
                                ),
                        title: Text(
                          song.title,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          song.artists.join(", "),
                          style: const TextStyle(color: Colors.grey),
                        ),
                        tileColor:
                            isSelected ? Colors.blue.withOpacity(0.3) : null,
                        onTap: () async {
                          if (multiSelectMode) {
                            setState(() {
                              if (isSelected) {
                                selectedSongIds.remove(song.id);
                              } else {
                                selectedSongIds.add(song.id);
                              }
                            });
                          } else {
                            // --- FIXED PLAYBACK LOGIC ---

                            final playlistProvider =
                                context.read<PlaylistProvider>();
                            final playerService =
                                context.read<PlayerStateProvider>();

                            // 1. Convert the list of UserSong models to Song models
                            final List<Song> nowPlayingSongs =
                                playlistProvider.songs
                                    .map(
                                      (u) => u.toSong(),
                                    ) // This method must be defined in UserSong
                                    .toList();

                            // 2. Set the player's queue/playlist and start at the selected index (index)
                            // This calls the new method we added to PlayerStateProvider
                            await playerService.setUserPlaylist(
                              nowPlayingSongs,
                              startIndex: index,
                            );

                            // 3. Navigate to the player screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AudioPlayerScreen(),
                              ),
                            );
                            // --- END FIXED PLAYBACK LOGIC ---
                          }
                        },
                        onLongPress: () {
                          setState(() {
                            multiSelectMode = true;
                            selectedSongIds.add(song.id);
                          });
                        },

                        trailing:
                            !multiSelectMode
                                ? null
                                : Checkbox(
                                  value: isSelected,
                                  onChanged: (val) {
                                    setState(() {
                                      if (val == true) {
                                        selectedSongIds.add(song.id);
                                      } else {
                                        selectedSongIds.remove(song.id);
                                      }
                                    });
                                  },
                                ),
                      );
                    },
                  );
                },
              ),
            ),

            // Multi-select bottom bar
            if (multiSelectMode && selectedSongIds.isNotEmpty)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteSelectedSongs(),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => _deleteSelectedSongs(),
                      child: Text(
                        '${selectedSongIds.length}  Songs remove form playlist',
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black87),
                      onPressed: () {
                        setState(() {
                          multiSelectMode = false;
                          selectedSongIds.clear();
                        });
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  // Add songs dialog
  // 🔹 Inside _showAddSongDialog

  void _deleteSelectedSongs() async {
    final provider = context.read<PlaylistProvider>();
    final appState = context.read<AuthStateProvider>();

    bool allSuccess = true;

    for (String songId in selectedSongIds) {
      final success = await provider.deleteSongFromPlaylist(
        playlistId: widget.playlistId,
        songId: songId,
        appState: appState,
      );
      if (!success) allSuccess = false;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          allSuccess ? 'Selected songs removed' : 'Failed to remove some songs',
        ),
      ),
    );

    setState(() {
      selectedSongIds.clear();
      multiSelectMode = false;
    });
  }

  Future<void> _fetchSongsWithTimeout() async {
    if (!mounted) return;

    try {
      final provider = Provider.of<SearchProvider>(context, listen: false);
      await provider.fetchSongs().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Loading timeout. Please check your connection.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        print('Error fetching songs: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load songs'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }
}
