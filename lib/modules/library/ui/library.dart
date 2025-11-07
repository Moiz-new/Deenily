import 'package:deenily/models/user_following_artists_model.dart';
import 'package:deenily/modules/library/ui/all_favsongs_screen.dart';
import 'package:deenily/modules/library/ui/artists_song_screen.dart';
import 'package:deenily/modules/library/ui/playlist_details_screen.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/following_artist_provider.dart';
import 'package:flutter/material.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../Core/Constant/app_color.dart';
import '../../../provider/FavoritesStateProvider.dart';
import '../../../provider/playlist_provider.dart';
import '../model/userplaylist_model.dart';

class Library extends StatefulWidget {
  const Library({super.key});

  @override
  State<Library> createState() => _LibraryState();
}

class _LibraryState extends State<Library> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController playlistController = TextEditingController();
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {

      _loadData(); // Load once after the first frame
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Check if Library tab became active again
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isCurrentTab = ModalRoute.of(context)?.isCurrent ?? false;
      if (isCurrentTab) {
        _loadData(); // refresh when tab becomes active
      }
    });
  }


  Future<void> _loadData() async {
    if (!mounted) return;

    final appState = context.read<AuthStateProvider>();
    final playlistProvider = context.read<PlaylistProvider>();
    final artistProvider = context.read<FollowingArtistProvider>();
    final favProvider = context.read<FavoritesStateProvider>();

    // Load all in parallel
    await Future.wait([
      playlistProvider.fetchUserPlaylists(appState),
      artistProvider.fetchFollowingArtists(appState),
      favProvider.fetchFavoriteSongs(),
    ]);

    if (mounted) {
      setState(() {}); // <- this ensures rebuild after data arrives
    }
  }

  Future<void> _onRefresh() async {
    await _loadData(); // Reuse same logic
  }


  void refreshData() {
    if (mounted) {
      _loadData();
    }
  }

  // Future<void> _onRefresh() async {
  //   final appState = context.read<AuthStateProvider>();
  //   await Future.wait([
  //     context.read<PlaylistProvider>().fetchUserPlaylists(appState),
  //     context.read<FollowingArtistProvider>().fetchFollowingArtists(appState),
  //     context.read<FavoritesStateProvider>().fetchFavoriteSongs(),
  //   ]);
  // }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox.shrink(),
        title: Text(
          AppLocalizations.of(context)!.library,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _onRefresh,
          ),
        ],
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
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // Add playlist button
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _showAddPlaylistDialog(context),
                      child: Row(
                        children: [
                          const Icon(Icons.add, color: Colors.white, size: 18),
                          const SizedBox(width: 5),
                          Text(
                            AppLocalizations.of(context)!.addplaylist,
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
                const SizedBox(height: 10),

                Consumer<FavoritesStateProvider>(
                  builder: (context, favoritesProvider, _) {
                    return InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AllFavsongsScreen()),
                      ),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: const Icon(Icons.favorite,
                              size: 55, color: Colors.red),
                        ),
                        title: const Text(
                          'Favorite Songs',
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          'All songs : ${favoritesProvider.favoriteSongsCount}',
                          style: TextStyle(color: Colors.grey.shade300),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 5),

                // Following Artists Section
                Consumer<FollowingArtistProvider>(
                  builder: (context, followingArtistProvider, _) {
                    final artists = followingArtistProvider.followingArtists;

                    if (artists.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section Header
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Following Artists',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${artists.length} ${artists.length == 1 ? 'Artist' : 'Artists'}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Artists List
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: artists.length,
                          itemBuilder: (context, index) {
                            final artist = artists[index];
                            final songCount = artist.songs?.length ?? 0;

                            return ListTile(
                              onTap: () {
                                followingArtistProvider.setSelectedArtist(artist);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ArtistsSongScreen(
                                      artistId: artist.id,
                                      artist: artist,
                                    ),
                                  ),
                                ).then((_) => _onRefresh());
                              },
                              onLongPress: () {
                                _showUnfollowBottomSheet(
                                    context, artist, followingArtistProvider);
                              },
                              leading: CircleAvatar(
                                radius: 27.5,
                                backgroundColor: Colors.white24,
                                backgroundImage: artist.profileImage != null &&
                                    artist.profileImage!.isNotEmpty
                                    ? NetworkImage(artist.profileImage!)
                                    : null,
                                child: artist.profileImage == null ||
                                    artist.profileImage!.isEmpty
                                    ? const Icon(
                                  Icons.person,
                                  size: 30,
                                  color: Colors.white,
                                )
                                    : null,
                              ),
                              title: Text(
                                artist.artistname ?? 'Unknown Artist',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                songCount > 0
                                    ? '$songCount ${songCount == 1 ? 'song' : 'songs'}'
                                    : 'Artist',
                                style: const TextStyle(color: Colors.grey),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white54,
                                size: 16,
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 10),
                      ],
                    );
                  },
                ),

                // User playlists fetched from API
                Consumer<PlaylistProvider>(
                  builder: (context, playlistProvider, _) {
                    final playlists = playlistProvider.playlists;

                    if (playlists.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: const Text(
                            'Your Playlists',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: playlists.length,
                          itemBuilder: (context, index) {
                            final UserPlaylist playlist = playlists[index];
                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: const Icon(Icons.queue_music,
                                    color: Colors.blueAccent, size: 55),
                              ),
                              title: Text(playlist.name,
                                  style: const TextStyle(color: Colors.white)),
                              subtitle: const Text('Custom playlist',
                                  style: TextStyle(color: Colors.grey)),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PlaylistDetailScreen(
                                        playlistId: playlist.id,
                                        playlistName: playlist.name),
                                  ),
                                ).then((_) => _onRefresh());
                              },
                              onLongPress: () {
                                _showDeleteBottomSheet(context, playlist);
                              },
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddPlaylistDialog(BuildContext context) {
    playlistController.clear();
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: AppColor.add_playlist,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.playlistname,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: playlistController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon:
                    const Icon(Icons.library_music, color: Colors.white),
                    hintText: AppLocalizations.of(context)!.typename,
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: AppColor.grey_button,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const Divider(height: 2, color: Colors.white),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        AppLocalizations.of(context)!.cancel,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _creating
                          ? null
                          : () async {
                        final name = playlistController.text.trim();
                        if (name.isEmpty) return;

                        final appState =
                        context.read<AuthStateProvider>();

                        setState(() => _creating = true);

                        final playlistProvider =
                        context.read<PlaylistProvider>();
                        final newPlaylist = await playlistProvider
                            .createPlaylist(name, appState);

                        setState(() => _creating = false);

                        if (newPlaylist != null) {
                          Navigator.pop(context);
                          _onRefresh();
                        }
                      },
                      child: _creating
                          ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        AppLocalizations.of(context)!.addlist,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteBottomSheet(BuildContext context, UserPlaylist playlist) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Icon(Icons.delete, color: Colors.red),
              const SizedBox(width: 12),
              TextButton(
                onPressed: () async {
                  final appState = context.read<AuthStateProvider>();
                  final playlistProvider = context.read<PlaylistProvider>();
                  final success = await playlistProvider.deletePlaylist(
                      playlist.id, appState);

                  Navigator.pop(context);
                  if (success) {
                    _onRefresh();
                  }
                },
                child: const Text(
                  'Delete Playlist',
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUnfollowBottomSheet(BuildContext context, FollowingArtist artist,
      FollowingArtistProvider provider) {
    final appState = context.read<AuthStateProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.person_remove, color: Colors.red),
                title: const Text(
                  'Stop Following',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await provider.unfollowArtist(artist.id, appState);
                  _onRefresh();
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel, color: Colors.black),
                title: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.black),
                ),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }
}