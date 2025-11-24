import 'package:deenily/Core/Constant/app_color.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/searchprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../provider/playlist_provider.dart';

class AddSongScreen extends StatefulWidget {
  final String playlistId;
  const AddSongScreen({super.key, required this.playlistId});

  @override
  State<AddSongScreen> createState() => _AddSongScreenState();
}

class _AddSongScreenState extends State<AddSongScreen> {
  List<String> selectedSongIds = [];
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Load all songs + playlist songs
    Future.microtask(() async {
      final searchProvider =
      Provider.of<SearchProvider>(context, listen: false);
      await searchProvider.fetchSongs(); // Load all songs

      // ⭐ Load existing playlist songs
      final playlistProvider =
      Provider.of<PlaylistProvider>(context, listen: false);
      final appState =
      Provider.of<AuthStateProvider>(context, listen: false);

      await playlistProvider.fetchPlaylistSongs(
        playlistId: widget.playlistId,
        appState: appState,
      );

      // ⭐ Mark already-added songs
      selectedSongIds =
          playlistProvider.songs.map((song) => song.id).toList();

      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon:
          const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColor.backgound_u,
        title: const Text(
          "Add Song",
          style: TextStyle(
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
          children: [
            // 🔍 Search bar
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.white54),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        style: const TextStyle(color: Colors.white),
                        cursorColor: Colors.white,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: "Search songs",
                          hintStyle: TextStyle(color: Colors.white54),
                        ),
                        onChanged: (query) async {
                          final provider = Provider.of<SearchProvider>(
                              context,
                              listen: false);

                          if (query.isEmpty || query.length < 3) {
                            await provider.fetchSongs();
                          } else {
                            provider.searchAllFields(query);
                          }
                          setState(() {});
                        },
                      ),
                    ),
                    if (searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () async {
                          searchController.clear();
                          final provider =
                          Provider.of<SearchProvider>(context,
                              listen: false);
                          await provider.fetchSongs();
                          setState(() {});
                        },
                        child:
                        const Icon(Icons.clear, color: Colors.white54),
                      ),
                  ],
                ),
              ),
            ),

            // 🎵 Song list
            Expanded(
              child: Consumer<SearchProvider>(
                builder: (context, searchProvider, _) {
                  if (searchProvider.isLoading) {
                    return const Center(
                        child:
                        CircularProgressIndicator(color: Colors.white));
                  }

                  final songs = searchProvider.songs;

                  if (songs.isEmpty) {
                    return Center(
                      child: Text(
                        searchController.text.isEmpty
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
                    backgroundColor: Colors.black,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: songs.length,
                      padding: const EdgeInsets.only(bottom: 100),
                      itemBuilder: (context, index) {
                        final song = songs[index];
                        final artistNames = song.artists
                            .map((a) => a.artistname)
                            .join(', ');

                        final bool alreadyAdded =
                        selectedSongIds.contains(song.id);

                        return Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade900,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: CheckboxListTile(
                            value: alreadyAdded,
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  selectedSongIds.add(song.id);
                                } else {
                                  selectedSongIds.remove(song.id);
                                }
                              });
                            },
                            activeColor: Colors.white,
                            checkColor: Colors.black,
                            controlAffinity:
                            ListTileControlAffinity.leading,
                            title: Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16),
                            ),
                            subtitle: Text(
                              artistNames.isNotEmpty
                                  ? artistNames
                                  : "Unknown Artist",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 13),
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

      // ADD BUTTON ----------------------------------------------------
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        color: Colors.black,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: selectedSongIds.isEmpty
              ? null
              : () async {
            final playlistProvider = Provider.of<PlaylistProvider>(
                context,
                listen: false);
            final appState =
            Provider.of<AuthStateProvider>(context,
                listen: false);

            final success =
            await playlistProvider.addSongsToPlaylist(
              playlistId: widget.playlistId,
              songIds: selectedSongIds,
              appState: appState,
            );

            if (!mounted) return;

            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text("Songs added successfully")),
              );
              Navigator.pop(context);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text("Failed to add songs")),
              );
            }
          },
          child: Text(
            "Add (${selectedSongIds.length})",
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
