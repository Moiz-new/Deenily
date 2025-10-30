import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../Core/Constant/app_color.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/songs_model.dart';
import '../../../models/userplaylist_model.dart';
import '../../../provider/app_state_provider.daet.dart';
import '../../../provider/playlist_provider.dart';
import '../../../screens/audioplayer_screen.dart';
import '../../../screens/mini_player.dart';
import '../../../services/api_services/all_songs_apiservice.dart';

class PlaylistDetailScreen extends StatefulWidget {
  final String playlistId;
  final String playlistName;

  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
    required this.playlistName,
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
                    onPressed: () => _showAddSongDialog(context, appState),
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
                            //
                            // final playlistProvider = context.read<PlaylistProvider>();
                            // final songs =playlistProvider.songs;
                            // final appState = context.read<AppStateProvider>();
                            // final nowPlayingSongs =songs.map((u)=>u.toSong()).toList();
                            // await appState.setAllSongsPlaylist(nowPlayingSongs,startIndex: index);
                            //   final provider = context.read<PlaylistProvider>();

                            // await appState.setUserPlaylist(
                            //   provider.songs.map((u) => u.toSong()).toList(),
                            //   startIndex: index,
                            // );
                            final playerService =
                                Provider.of<PlayerStateProvider>(
                                  context,
                                  listen: false,
                                );
                            await playerService.playSong(index);
                            // 2. Player screen open karo
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AudioPlayerScreen(),
                              ),
                            );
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
  Future<void> _showAddSongDialog(
    BuildContext context,
    AuthStateProvider appState,
  ) async {
    List<Song> songs = [];
    List<Song> filteredSongs = [];
    List<String> selectedSongIdsDialog = [];
    TextEditingController searchController = TextEditingController();
    bool loading = true;

    final fetchedSongs = await fetchSongs();
    if (!mounted) return;
    songs = fetchedSongs;
    filteredSongs = songs;
    loading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppColor.add_playlist,
              title: Text(
                AppLocalizations.of(context)!.addsong,
                style: TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child:
                    loading
                        ? const Center(child: CircularProgressIndicator())
                        : Column(
                          children: [
                            TextField(
                              controller: searchController,
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                hintText:
                                    AppLocalizations.of(context)!.searchsongs,
                                hintStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Colors.white,
                                ),
                                filled: true,
                                fillColor: AppColor.grey_button,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  filteredSongs =
                                      songs
                                          .where(
                                            (s) =>
                                                s.title.toLowerCase().contains(
                                                  value.toLowerCase(),
                                                ) ||
                                                s.artists
                                                    .toLowerCase()
                                                    .contains(
                                                      value.toLowerCase(),
                                                    ),
                                          )
                                          .toList();
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: ListView.builder(
                                itemCount: filteredSongs.length,
                                itemBuilder: (context, index) {
                                  final song = filteredSongs[index];
                                  final isSelected = selectedSongIdsDialog
                                      .contains(song.id);

                                  return CheckboxListTile(
                                    value: isSelected,
                                    onChanged: (val) {
                                      setState(() {
                                        if (val == true) {
                                          selectedSongIdsDialog.add(song.id);
                                        } else {
                                          selectedSongIdsDialog.remove(song.id);
                                        }
                                      });
                                    },
                                    secondary: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        song.coverImage,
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
                                    ),
                                    title: Text(
                                      song.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    subtitle: Text(
                                      song.artists,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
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
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                TextButton(
                  onPressed:
                      selectedSongIdsDialog.isEmpty
                          ? null
                          : () async {
                            final provider = context.read<PlaylistProvider>();
                            final success = await provider.addSongsToPlaylist(
                              playlistId: widget.playlistId,
                              songIds: selectedSongIdsDialog,
                              appState: appState,
                            );

                            if (!mounted) return;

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
                    style: TextStyle(color: Colors.white70),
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
}
