import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../provider/trandingsongs_provider.dart';

class TopSongsScreen extends StatefulWidget {
  const TopSongsScreen({super.key});

  @override
  State<TopSongsScreen> createState() => _TopSongsScreenState();
}

class _TopSongsScreenState extends State<TopSongsScreen> {
  final ScrollController _scrollController = ScrollController();
  int _itemsPerPage = 10;
  int _currentMax = 10;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    // listen for scroll to load more
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !_isLoadingMore) {
        _loadMore();
      }
    });
  }

  void _loadMore() {
    final provider = context.read<TrendingProvider>();
    final totalSongs = provider.trendingData?.songs?.length ?? 0;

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
    return ChangeNotifierProvider(
      create: (_) => TrendingProvider()..fetchTrendingSongs(),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 16),
          ),
          title: Text(
            AppLocalizations.of(context)!.trendingsongs,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          backgroundColor: AppColor.backgound_u,
          elevation: 0,
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColor.backgound_u, AppColor.backgound_l],
            ),
          ),
          child: Consumer<TrendingProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.error != null) {
                return Center(
                  child: Text(provider.error!, style: const TextStyle(color: Colors.white)),
                );
              }

              final songs = provider.trendingData?.songs ?? [];
              if (songs.isEmpty) {
                return const Center(
                  child: Text('No trending songs found',
                      style: TextStyle(color: Colors.white)),
                );
              }

              final displaySongs = songs.take(_currentMax).toList();

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(15),
                itemCount: displaySongs.length + 1,
                itemBuilder: (context, index) {
                  if (index == displaySongs.length) {
                    return _isLoadingMore
                        ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    )
                        : const SizedBox.shrink();
                  }

                  final song = displaySongs[index];
                  final artistNames =
                  song.artists.map((a) => a.artistName).join(', ');

                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.coverImage,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(width: 50, height: 50, color: Colors.grey),
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      artistNames,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    onTap: () {
                      final appState =
                      Provider.of<PlayerStateProvider>(context, listen: false);
                      final trendingSongs =
                          provider.trendingData?.songs ?? [];
                      appState.setTrendingPlaylist(trendingSongs, startIndex: index);
                      appState.playSong(index);
                    },
                  );
                },
              );
            },
          ),
        ),
        bottomNavigationBar: const MiniPlayer(),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
