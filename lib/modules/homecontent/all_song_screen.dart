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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<SongsStateProvider>(context, listen: false);
      if (provider.allSongs.isEmpty) {
        provider.fetchAllSongs();
      }
    });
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
        elevation: 0,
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
            colors: [
              AppColor.backgound_u,
              AppColor.backgound_l,
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Builder(
                builder: (context) {
                  // Listen to songs provider for loading and data
                  final songsProvider = Provider.of<SongsStateProvider>(context);

                  // DON'T listen to player provider (listen: false)
                  // We'll use it only for actions
                  final playerProvider = Provider.of<PlayerStateProvider>(
                    context,
                    listen: false,
                  );

                  if (songsProvider.allSongsLoading) {
                    return const Center(child: ColorChangingLoader());
                  }

                  final allSongs = songsProvider.allSongs;

                  if (allSongs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No songs found.',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: allSongs.length,
                    itemBuilder: (context, index) {
                      final song = allSongs[index];

                      // Use Selector for individual items to check playing state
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
                            title: Text(
                              song.title,
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              song.artists,
                              style: const TextStyle(color: Colors.grey),
                            ),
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
