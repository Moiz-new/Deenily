
import 'package:deenily/modules/homecontent/ablums_list.dart';
import 'package:deenily/modules/homecontent/albums_carousel.dart';
import 'package:deenily/modules/homecontent/mixed_songs_scren.dart';
import 'package:deenily/modules/homecontent/tagsongsscreen.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/SongsStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../Core/Constant/app_color.dart';
import '../models/now_playing_model.dart';
import '../modules/homecontent/all_song_screen.dart';
import '../modules/homecontent/top_songs_screen.dart';
import '../modules/library/ui/library.dart';
import '../modules/search/ui/search_screen.dart';
import '../modules/setting/setting.dart';
import '../provider/albums_provider.dart';
import '../provider/homecontent_provder.dart';
import '../provider/mixedsong_provider.dart';
import '../provider/tagsongs_provider.dart';
import '../provider/trandingsongs_provider.dart';
import 'mini_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _previousIndex = 0;

  final GlobalKey<_HomeContentState> _homeContentKey =
  GlobalKey<_HomeContentState>();
  final GlobalKey _searchKey = GlobalKey();
  final GlobalKey _libraryKey = GlobalKey();
  final GlobalKey _settingKey = GlobalKey();

  List<Widget> get _pages => [
    HomeContent(key: _homeContentKey),
    SearchScreen(key: _searchKey),
    Library(key: _libraryKey),
    Setting(key: _settingKey),
  ];

  final List<Map<String, dynamic>> _bottomNavItems = [
    {"icon": Icons.home, "label": "Home"},
    {"icon": Icons.search, "label": "Search"},
    {"icon": Icons.library_music, "label": "Library"},
    {"icon": Icons.settings, "label": "Settings"},
  ];

  void _onItemTapped(int index) {
    setState(() {
      _previousIndex = _selectedIndex;
      _selectedIndex = index;
    });

    if (index == 0 && _previousIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _homeContentKey.currentState?.refreshData();
      });
    }
  }

  Future<bool> _onWillPop() async {
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TrendingProvider()..fetchTrendingSongs(),
      child: WillPopScope(
        onWillPop: _onWillPop,
        child: Scaffold(
          body: Stack(
            children: [
              IndexedStack(index: _selectedIndex, children: _pages),
              const Align(
                alignment: Alignment.bottomCenter,
                child: MiniPlayer(),
              ),
            ],
          ),
          bottomNavigationBar: _buildBottomBar(),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: const BoxDecoration(color: AppColor.bottom_bar),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: AppColor.text_color,
          unselectedItemColor: Colors.white,
          items: _bottomNavItems
              .map(
                (item) => BottomNavigationBarItem(
              icon: Icon(item['icon']),
              label: '',
            ),
          )
              .toList(),
        ),
      ),
    );
  }
}

// ------------------------- HomeContent -------------------------

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  @override
  bool get wantKeepAlive => true;

  bool _hasLoadedInitially = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasLoadedInitially && mounted) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            _loadAllData();
            _hasLoadedInitially = true;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      refreshData();
    }
  }

  void refreshData() {
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _loadAllData();
        }
      });
    }
  }

  void _loadAllData() async {
    if (!mounted) return;

    try {
      if (mounted) {
        setState(() {});
      }

      await Future.wait([
        context.read<SongsStateProvider>().fetchAllSongs().timeout(
          const Duration(seconds: 10),
        ),
        context.read<TrendingProvider>().fetchTrendingSongs().timeout(
          const Duration(seconds: 10),
        ),
      ]).catchError((error) {
        print('Essential data loading failed: $error');
      });

      Future.wait([
        context
            .read<HomeContentProvider>()
            .loadAllData(context)
            .timeout(const Duration(seconds: 15)),
        context.read<DashboardProvider>().fetchDashboardTags().timeout(
          const Duration(seconds: 10),
        ),
        context.read<MixedSongProvider>().fetchMixedSongs().timeout(
          const Duration(seconds: 10),
        ),
        context.read<AlbumsProvider>().fetchAlbums().timeout(
          const Duration(seconds: 10),
        ),
      ]).catchError((error) {
        print('Secondary data loading failed: $error');
      });

      final provider = context.read<SongsStateProvider>();
      provider
          .refreshCurrentSongData()
          .timeout(const Duration(seconds: 5))
          .catchError((error) {
        print('Current song refresh failed: $error');
      });
    } catch (e) {
      print('Error loading data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load some content. Pull to refresh.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox.shrink(),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColor.backgound_u,
        title: Text(
          AppLocalizations.of(context)!.home,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.refresh, color: Colors.white),
          //   onPressed: refreshData,
          // ),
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
          onRefresh: () async {
            refreshData();
          },
          child: SingleChildScrollView(
            // Extra bottom padding so content doesn't sit under MiniPlayer + bottom bar
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ------------------ TAGS ------------------
                Consumer<DashboardProvider>(
                  builder: (context, dashboardProvider, _) {
                    if (dashboardProvider.isLoading) {
                      return const SizedBox(
                        height: 40,
                        child: Center(
                          child: SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }

                    final tags = dashboardProvider.dashboardData?.tags ?? [];

                    if (tags.isEmpty) {
                      return const SizedBox(
                        height: 40,
                        child: Center(
                          child: Text(
                            "No tags available",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      );
                    }

                    return SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: tags.length,
                        itemBuilder: (context, index) {
                          final tag = tags[index];
                          final songCount = tag.songs?.length ?? 0;

                          return GestureDetector(
                            onTap: () {
                              if (songCount > 0) {
                                dashboardProvider.selectTag(tag);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => Tagsongsscreen(tag: tag),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'No songs in ${tag.tag ?? "this tag"}',
                                    ),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            child: _buildCategoryContainer(
                              tag.tag ?? 'Unknown',
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                const SizedBox(height: 15),

                // ------------------ TOP SONGS ------------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.trendingsongs,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TopSongsScreen(),
                        ),
                      ),
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Consumer<TrendingProvider>(
                  builder: (context, trendingProvider, _) {
                    if (trendingProvider.isLoading) {
                      return const SizedBox(
                        height: 200,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final songs = trendingProvider.trendingData?.songs ?? [];

                    if (songs.isEmpty) {
                      return const SizedBox(
                        height: 200,
                        child: Center(
                          child: Text(
                            'No trending songs found',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      );
                    }

                    final displaySongs =
                    songs.length > 6 ? songs.sublist(0, 6) : songs;

                    // 🔧 FIX: make grid tiles safe even with larger text scale
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: displaySongs.length,
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.60,
                          ),
                          itemBuilder: (context, index) {
                            final song = displaySongs[index];
                            final artistNames = song.artists
                                .map((a) => a.artistName)
                                .join(', ');

                            return LayoutBuilder(
                              builder: (context, itemConstraints) {
                                final tileHeight = itemConstraints.maxHeight;
                                // Use ~65% of tile height for image, rest for text
                                final imageHeight = tileHeight * 0.65;

                                return InkWell(
                                  onTap: () async {
                                    final appState =
                                    Provider.of<PlayerStateProvider>(
                                      context,
                                      listen: false,
                                    );
                                    final trendingSongs =
                                        trendingProvider.trendingData?.songs ??
                                            [];
                                    appState.setTrendingPlaylist(
                                      trendingSongs,
                                      startIndex: index,
                                    );
                                    appState.playSong(index);
                                  },
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: SizedBox(
                                          height: imageHeight,
                                          width: double.infinity,
                                          child: Image.network(
                                            song.coverImage,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                                  color: Colors.grey,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Flexible(
                                        child: Text(
                                          song.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Flexible(
                                        child: Text(
                                          artistNames.isNotEmpty
                                              ? artistNames
                                              : AppLocalizations.of(
                                              context)!
                                              .unknownArtist,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 15),

                // ------------------ MIXED FOR YOU ------------------
                Text(
                  AppLocalizations.of(context)!.mixedforyou,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                Consumer<MixedSongProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.mixedSongs.isEmpty) {
                      return const Center(
                        child: Text(
                          "No mixed playlists available",
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: SizedBox(
                        height: 210,
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.mixedSongs.length,
                          itemBuilder: (context, index) {
                            final playlist = provider.mixedSongs[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MixedSongsScren(
                                      playlistId: playlist.id,
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding:
                                const EdgeInsets.only(right: 16.0),
                                child: SizedBox(
                                  width: 150,
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                        child: Image.network(
                                          playlist.coverImage,
                                          height: 150,
                                          width: 150,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (_, __, ___) =>
                                              Container(
                                                color: Colors.grey,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        playlist.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),

                // ------------------ ALBUMS ------------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.albums,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AlbumsList(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const AlbumsCarousel(),

                // ------------------ ALL SONGS ------------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.allsongs,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AllSongsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Consumer2<SongsStateProvider, PlayerStateProvider>(
                  builder: (context, provider, player, _) {
                    if (provider.allSongsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final songs = provider.allSongs;
                    if (songs.isEmpty) {
                      return const Center(
                        child: Text(
                          'No songs found',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    }

                    final limitedSongs = songs.take(10).toList();

                    return SizedBox(
                      height: 220,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding:
                        const EdgeInsets.symmetric(horizontal: 8),
                        itemCount: limitedSongs.length,
                        itemBuilder: (context, index) {
                          final song = limitedSongs[index];
                          return Padding(
                            padding:
                            const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () async {
                                await player.setAllSongsPlaylist(
                                  songs,
                                  startIndex: index,
                                );
                                await player.playSong(index);
                              },
                              child: _buildApiSongCard(
                                song,
                                imageWidth: 140,
                                imageHeight: 140,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------ Helper Widgets ------------------

  Widget _buildCategoryContainer(String label) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    margin: const EdgeInsets.only(right: 8),
    decoration: BoxDecoration(
      color: AppColor.button_background_color,
      borderRadius: BorderRadius.circular(20),
      border:
      Border.all(color: Colors.white.withOpacity(0.2), width: 1),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );

  Widget _buildApiSongCard(
      NowPlayingSong song, {
        double imageWidth = 140,
        double imageHeight = 140,
      }) {
    return SizedBox(
      width: imageWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              song.coverImage,
              width: imageWidth,
              height: imageHeight,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: imageWidth,
                height: imageHeight,
                color: Colors.grey,
                child:
                const Icon(Icons.music_note, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  song.artists.isNotEmpty ? song.artists : "Unknown Artist",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                  const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
