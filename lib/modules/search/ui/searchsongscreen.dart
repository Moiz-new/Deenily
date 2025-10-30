import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/SongsStateProvider.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart'; // ADD THIS
import 'dart:async'; // ADD THIS for debouncing
import '../../../Core/Constant/app_color.dart';
import '../../../provider/app_state_provider.daet.dart';
import '../../../provider/searchprovider.dart';

class SongsScreen extends StatefulWidget {
  final bool autoFocus;

  const SongsScreen({super.key, this.autoFocus = false});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce; // For search debouncing

  @override
  void initState() {
    super.initState();

    // Delay initial fetch to prevent ANR
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _fetchSongsWithTimeout();
        }
      });
    });

    // Auto focus search bar with delay
    if (widget.autoFocus) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          FocusScope.of(context).requestFocus(_focusNode);
        }
      });
    }

    // Debounced search listener
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Debounced search - prevents too many API calls
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {}); // Update UI for clear button

        final query = _searchController.text.trim();
        if (query.length >= 3) {
          // Only search if 3+ characters
          final provider = Provider.of<Searchprovider>(context, listen: false);
          provider.searchAllFields(query);
        } else if (query.isEmpty) {
          // Clear search if empty
          final provider = Provider.of<Searchprovider>(context, listen: false);
          provider.clearSearch();
        }
      }
    });
  }

  // Fetch songs with timeout
  Future<void> _fetchSongsWithTimeout() async {
    if (!mounted) return;

    try {
      final provider = Provider.of<Searchprovider>(context, listen: false);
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

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<Searchprovider>(context);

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
          // Refresh button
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
              // Styled Search Bar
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
                            final provider = Provider.of<Searchprovider>(
                              context,
                              listen: false,
                            );
                            provider.clearSearch();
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

              // Search hint for minimum 3 characters
              if (_searchController.text.isNotEmpty &&
                  _searchController.text.length < 3)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Colors.white54,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Type at least 3 characters to search",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

              // Songs list
              Expanded(
                child: provider.isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : provider.songs.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _searchController.text.isEmpty
                            ? Icons.library_music_outlined
                            : Icons.search_off,
                        size: 64,
                        color: Colors.white30,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchController.text.isEmpty
                            ? "No songs available"
                            : "No songs found",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (_searchController.text.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: TextButton.icon(
                            onPressed: _fetchSongsWithTimeout,
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.white70,
                            ),
                            label: const Text(
                              'Tap to reload',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                    ],
                  ),
                )
                    : RefreshIndicator(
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
                        child: ListTile(
                          onTap: () async {
                            try {
                              final appState = Provider.of<PlayerStateProvider>(
                                context,
                                listen: false,
                              );

                              // Set the search results as playlist
                              await appState.setAllSongsPlaylist(
                                provider.songs.map((s) {
                                  // Convert SearchSong to NowPlayingSong if needed
                                  // Or directly use if types are compatible
                                  return s;
                                }).toList(),
                                startIndex: index,
                              );

                              await appState.playSong(index);
                            } catch (e) {
                              print('Error playing song: $e');
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Failed to play song'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            }
                          },
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: song.coverImage,
                              height: 50,
                              width: 50,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                height: 50,
                                width: 50,
                                color: Colors.grey[800],
                                child: const Center(
                                  child: SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white54,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) {
                                return Container(
                                  height: 50,
                                  width: 50,
                                  color: Colors.grey[800],
                                  child: const Icon(
                                    Icons.music_note,
                                    color: Colors.white54,
                                  ),
                                );
                              },
                            ),
                          ),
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
                          trailing: Icon(
                            Icons.play_circle_outline,
                            color: Colors.white70,
                            size: 28,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}