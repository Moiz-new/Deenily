import 'package:cached_network_image/cached_network_image.dart'
    show CachedNetworkImage;
import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/searchprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../Core/Constant/app_color.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/songs_model.dart'; // <--- Ensure this model is the 'Song' model expected by PlayerStateProvider
import '../../../models/userplaylist_model.dart';
import '../../../provider/app_state_provider.daet.dart';
import '../../../provider/playlist_provider.dart';
import '../../../screens/audioplayer_screen.dart';
import '../../../screens/mini_player.dart';
import '../../../services/api_services/all_songs_apiservice.dart';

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
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _searchController = TextEditingController();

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
    final appState = context.watch<AuthStateProvider>();
    final provider = Provider.of<SearchProvider>(context);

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
                        () => _showAddSongDialog(context, appState, provider),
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

                            final playlistProvider = context.read<PlaylistProvider>();
                            final playerService = context.read<PlayerStateProvider>();

                            // 1. Convert the list of UserSong models to Song models
                            final List<Song> nowPlayingSongs = playlistProvider.songs
                                .map((u) => u.toSong()) // This method must be defined in UserSong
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
  Future<void> _showAddSongDialog(
      BuildContext context,
      AuthStateProvider appState,
      SearchProvider provider,
      ) async {
    List<String> selectedSongIdsDialog = [];
    TextEditingController _searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // ✅ Fetch all songs once when dialog first builds
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              final searchProvider =
              Provider.of<SearchProvider>(context, listen: false);
              if (searchProvider.songs.isEmpty) {
                await searchProvider.fetchSongs(); // 👈 load all songs initially
              }
            });

            return AlertDialog(
              backgroundColor: AppColor.add_playlist,
              title: Text(
                AppLocalizations.of(context)!.addsong,
                style: const TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: Column(
                  children: [
                    // 🔍 Search bar
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColor.grey_button,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: Colors.white54),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                style: const TextStyle(color: Colors.white),
                                cursorColor: Colors.white,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText:
                                  AppLocalizations.of(context)!.searchsongs,
                                  hintStyle: const TextStyle(
                                    color: Colors.white54,
                                  ),
                                ),
                                onChanged: (query) async {
                                  final searchProvider =
                                  Provider.of<SearchProvider>(
                                    context,
                                    listen: false,
                                  );

                                  // ✅ show all if query is cleared
                                  if (query.isEmpty || query.length < 3) {
                                    await searchProvider.fetchSongs();
                                  } else {
                                    searchProvider.searchAllFields(query);
                                  }
                                },
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              GestureDetector(
                                onTap: () async {
                                  _searchController.clear();
                                  final searchProvider =
                                  Provider.of<SearchProvider>(
                                    context,
                                    listen: false,
                                  );
                                  await searchProvider.fetchSongs(); // ✅ reload all
                                  setState(() {});
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  child: const Icon(
                                    Icons.clear,
                                    color: Colors.white54,
                                    size: 20,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // 🔹 Song list (auto-updates via provider)
                    Expanded(
                      child: Consumer<SearchProvider>(
                        builder: (context, searchProvider, _) {
                          if (searchProvider.isLoading) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            );
                          }

                          final songs = searchProvider.songs;

                          if (songs.isEmpty) {
                            return Center(
                              child: Text(
                                _searchController.text.isEmpty
                                    ? "No songs available"
                                    : "No songs found",
                                style: const TextStyle(color: Colors.white70),
                              ),
                            );
                          }

                          return RefreshIndicator(
                            onRefresh: () async {
                              await searchProvider.fetchSongs();
                            },
                            color: Colors.white,
                            backgroundColor: AppColor.backgound_u,
                            child: ListView.builder(

                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: songs.length,
                              padding: const EdgeInsets.only(bottom: 80),
                              itemBuilder: (context, index) {
                                final song = songs[index];
                                final artistNames = song.artists
                                    .map((a) => a.artistname)
                                    .join(', ');

                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColor.grey_button.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: CheckboxListTile(
                                    value:
                                    selectedSongIdsDialog.contains(song.id),
                                    onChanged: (bool? value) {
                                      setState(() {
                                        if (value == true) {
                                          selectedSongIdsDialog.add(song.id);
                                        } else {
                                          selectedSongIdsDialog.remove(song.id);
                                        }
                                      });
                                    },
                                    controlAffinity:
                                    ListTileControlAffinity.leading,
                                    title: Text(
                                      song.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    subtitle: Text(
                                      artistNames.isNotEmpty
                                          ? artistNames
                                          : 'Unknown Artist',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppLocalizations.of(context)!.cancel,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                TextButton(
                  onPressed: selectedSongIdsDialog.isEmpty
                      ? null
                      : () async {
                    final playlistProvider =
                    context.read<PlaylistProvider>();
                    final success = await playlistProvider.addSongsToPlaylist(
                      playlistId: widget.playlistId,
                      songIds: selectedSongIdsDialog,
                      appState: appState,
                    );

                    if (!context.mounted) return;

                    if (success) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Songs added successfully'),
                        ),
                      );
                      await _loadPlaylistSongs();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to add songs'),
                        ),
                      );
                    }
                  },
                  child: Text(
                    AppLocalizations.of(context)!.add,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }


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