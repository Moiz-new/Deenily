import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/SongsStateProvider.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../l10n/app_localizations.dart';
import '../../provider/app_state_provider.daet.dart';
import '../../provider/mixedsong_provider.dart';
import '../../models/mixedsong_model.dart';

class MixedSongsScren extends StatefulWidget {
  final String playlistId;
  const MixedSongsScren({super.key, required this.playlistId});

  @override
  State<MixedSongsScren> createState() => _MixedSongsScrenState();
}

class _MixedSongsScrenState extends State<MixedSongsScren> {
  MixedSong? playlist;

  final ScrollController _scrollController = ScrollController();
  int _itemsPerPage = 10;
  int _currentMax = 10;
  bool _isLoadingMore = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = Provider.of<MixedSongProvider>(context, listen: false);
    playlist = provider.getPlaylistById(widget.playlistId);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore) {
      _loadMore();
    }
  }

  void _loadMore() {
    final totalSongs = playlist?.songs.length ?? 0;
    if (_currentMax < totalSongs) {
      setState(() {
        _isLoadingMore = true;
      });

      Future.delayed(const Duration(milliseconds: 500), () {
        setState(() {
          _currentMax = (_currentMax + _itemsPerPage).clamp(0, totalSongs);
          _isLoadingMore = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final songs = playlist?.songs ?? [];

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
          playlist?.title ?? AppLocalizations.of(context)!.allsongs,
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
            colors: [
              AppColor.backgound_u,
              AppColor.backgound_l,
            ],
          ),
        ),
        child: songs.isEmpty
            ? const Center(
          child: Text(
            "No songs available",
            style: TextStyle(color: Colors.white),
          ),
        )
            : ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: (_currentMax < songs.length
              ? _currentMax
              : songs.length) +
              1,
          itemBuilder: (context, index) {
            if (index >= songs.length) {
              // Show loading spinner at end
              return _isLoadingMore
                  ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: CircularProgressIndicator(
                      color: Colors.white),
                ),
              )
                  : const SizedBox.shrink();
            }

            final song = songs[index];
            return GestureDetector(
              onTap: () async {
                final appState = Provider.of<PlayerStateProvider>(
                  context,
                  listen: false,
                );
                await appState.setMixedSong(songs, startIndex: index);
                await appState.playSong(index);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.coverImage,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            song.artists
                                .map((a) => a.artistName)
                                .join(", "),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
