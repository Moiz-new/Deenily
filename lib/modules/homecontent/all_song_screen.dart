import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../models/now_playing_model.dart';
import '../../provider/PlayerStateProvider.dart';
import '../../provider/SongsStateProvider.dart';
import '../../provider/app_state_provider.daet.dart';
import 'package:deenily/l10n/app_localizations.dart';

class AllSongsScreen extends StatefulWidget {
  const AllSongsScreen({super.key});

  @override
  State<AllSongsScreen> createState() => _AllSongsScreenState();
}

class _AllSongsScreenState extends State<AllSongsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<SongsStateProvider>(context, listen: false);
      if (provider.allSongs.isEmpty) {
        provider.fetchAllSongs();
      }
    });

    _scrollController.addListener(() {
      final provider = Provider.of<SongsStateProvider>(context, listen: false);
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !provider.isFetchingMore) {
        provider.fetchAllSongs(loadMore: true);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
        backgroundColor: AppColor.backgound_u,
        title: Text(
          AppLocalizations.of(context)!.allsongs,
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
            colors: [AppColor.backgound_u, AppColor.backgound_l],
          ),
        ),
        child: Consumer<SongsStateProvider>(
          builder: (context, songsProvider, _) {
            if (songsProvider.allSongsLoading && songsProvider.allSongs.isEmpty) {
              return const Center(child: ColorChangingLoader());
            }

            final allSongs = songsProvider.allSongs;

            if (allSongs.isEmpty) {
              return const Center(
                child: Text('No songs found.', style: TextStyle(color: Colors.white)),
              );
            }

            return RefreshIndicator(
              color: Colors.white,
              backgroundColor: AppColor.backgound_u,
              onRefresh: () async {
                await songsProvider.fetchAllSongs(loadMore: false);
              },
              child: ListView.builder(
                controller: _scrollController,
                itemCount: allSongs.length + 1, // +1 for loader
                itemBuilder: (context, index) {
                  if (index == allSongs.length) {
                    // show loader at bottom
                    return songsProvider.isFetchingMore
                        ? const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Center(child: ColorChangingLoader()),
                    )
                        : const SizedBox.shrink();
                  }

                  final song = allSongs[index];
                  final playerProvider = Provider.of<PlayerStateProvider>(
                    context,
                    listen: false,
                  );

                  return Selector<PlayerStateProvider, bool>(
                    selector: (_, provider) =>
                    provider.currentPlayingIndex == index &&
                        provider.currentSource == PlaylistSource.allSongs,
                    builder: (context, isPlaying, _) {
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            song.coverImage,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.music_note, color: Colors.white),
                          ),
                        ),
                        title: Text(song.title, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(song.artists,
                            style: const TextStyle(color: Colors.grey)),
                        trailing: isPlaying
                            ? const Icon(Icons.play_arrow, color: Colors.green)
                            : null,
                        onTap: () async {
                          await playerProvider.setAllSongsPlaylist(
                            songsProvider.allSongs,
                            startIndex: index,
                          );
                          await playerProvider.playSong(index);
                        },
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
