import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import '../../../Core/Constant/app_color.dart';
import '../../../provider/searchprovider.dart';
import '../../../models/now_playing_model.dart';

class SongsScreen extends StatefulWidget {
  final bool autoFocus;

  const SongsScreen({super.key, this.autoFocus = false});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _fetchSongsWithTimeout();
      });
    });

    if (widget.autoFocus) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) FocusScope.of(context).requestFocus(_focusNode);
      });
    }

    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) {
      setState(() {});
      final query = _searchController.text.trim();
      Provider.of<SearchProvider>(context, listen: false).searchAllFields(query);
    }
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
        debugPrint('Error fetching songs: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to load songs'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SearchProvider>(context);

    return Scaffold(
      backgroundColor: AppColor.backgound_u,
      appBar: AppBar(
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.searchsongs,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchSongsWithTimeout,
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
        child: SafeArea(
          child: Column(
            children: [
              // Search Bar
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
                          focusNode: _focusNode,
                          controller: _searchController,
                          autofocus: widget.autoFocus,
                          style: const TextStyle(color: Colors.white),
                          cursorColor: Colors.white,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: AppLocalizations.of(context)!.searchsongs,
                            hintStyle: const TextStyle(color: Colors.white54),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            Provider.of<SearchProvider>(context, listen: false)
                                .clearSearch();
                          },
                          child: const Icon(Icons.clear,
                              color: Colors.white54, size: 20),
                        ),
                    ],
                  ),
                ),
              ),

              if (_searchController.text.isNotEmpty &&
                  _searchController.text.length < 3)
                Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline, color: Colors.white54, size: 16),
                      SizedBox(width: 8),
                      Text(
                        "Type at least 3 characters to search",
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: provider.isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : _searchController.text.isEmpty
                    ? _emptySearchUI()
                    : _searchController.text.length < 3
                    ? _minCharUI()
                    : provider.songs.isEmpty
                    ? _noResultsUI()
                    : _songList(provider),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  Widget _emptySearchUI() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 70, color: Colors.white30),
          SizedBox(height: 16),
          Text(
            "Please search a song",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            "Start typing to search",
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _minCharUI() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 60, color: Colors.white30),
          SizedBox(height: 16),
          Text(
            "Type at least 3 characters",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _noResultsUI() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 70, color: Colors.white30),
          SizedBox(height: 16),
          Text(
            "No songs found",
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _songList(SearchProvider provider) {
    return RefreshIndicator(
      onRefresh: _fetchSongsWithTimeout,
      color: Colors.white,
      backgroundColor: AppColor.backgound_u,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: provider.songs.length,
        padding: const EdgeInsets.only(bottom: 80),
        itemBuilder: (context, index) {
          final song = provider.songs[index];
          final artistNames = song.artists
              .map((a) => a.artistname)
              .where((name) => name.isNotEmpty)
              .join(', ');

          final player = Provider.of<PlayerStateProvider>(context);
          final isPlayingSong = player.currentPlayingIndex == index;

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
            decoration: BoxDecoration(
              color: AppColor.grey_button.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              onTap: () => _playSong(context, index),
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: song.coverImage,
                  height: 50,
                  width: 50,
                  fit: BoxFit.cover,
                ),
              ),

              title: Text(
                song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),

              subtitle: Text(
                artistNames.isNotEmpty ? artistNames : 'Unknown Artist',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),

              trailing: Icon(
                isPlayingSong
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_outline,
                color: isPlayingSong ? Colors.greenAccent : Colors.white70,
                size: 32,
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _playSong(BuildContext context, int index) async {
    try {
      // ✅ Hide keyboard when song is selected
      FocusScope.of(context).unfocus();

      final searchProvider =
      Provider.of<SearchProvider>(context, listen: false);
      final playerProvider =
      Provider.of<PlayerStateProvider>(context, listen: false);

      if (searchProvider.songs.isEmpty) {
        throw Exception('No songs available to play');
      }

      final nowPlayingSongs = searchProvider.songs
          .map((searchSong) => NowPlayingSong.fromSearchModel(searchSong))
          .toList();

      await playerProvider.setAllSongsPlaylist(
        nowPlayingSongs,
        startIndex: index,
      );
    } catch (e) {
      debugPrint('❌ Error playing song: $e');
    }
  }
}
