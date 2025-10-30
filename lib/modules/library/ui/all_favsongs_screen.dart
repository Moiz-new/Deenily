import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/provider/FavoritesStateProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../Core/Constant/app_color.dart';
import '../../../Core/utils/colorloader.dart';
import '../../../provider/app_state_provider.daet.dart';
import '../../../screens/mini_player.dart';
import '../../../Core/Constant/favortie_button_service.dart'; // contains FavoriteButton

class AllFavsongsScreen extends StatefulWidget {
  const AllFavsongsScreen({Key? key}) : super(key: key);

  @override
  State<AllFavsongsScreen> createState() => _AllFavsongsScreenState();
}

class _AllFavsongsScreenState extends State<AllFavsongsScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch favorites once the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesStateProvider>().fetchFavoriteSongs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox.shrink(),
        title:  Text(
       AppLocalizations.of(context)!.favsong,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Gradient background
          Container(
            width: double.infinity,
            height: double.infinity,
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
            child: Consumer2<FavoritesStateProvider, PlayerStateProvider>(
              builder: (context, appState, child, player) {
                if (appState.favoritesLoading) {
                  return const Center(child: ColorChangingLoader());
                }

                final songs = appState.favoriteSongs;

                if (songs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No favorite songs found.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.only(
                    left: 10,
                    right: 10,
                    top: 10,
                    bottom: 90, // leave space for MiniPlayer
                  ),
                  child: ListView.separated(
                    itemCount: songs.length,
                    separatorBuilder: (_, __) => const Divider(
                      color: Colors.transparent,
                    ),
                    itemBuilder: (context, index) {
                      final song = songs[index];

                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            song.coverImage,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const Icon(Icons.music_note, color: Colors.white),
                          ),
                        ),
                        title: Text(
                          song.title,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          // handle artists as List or String
                          (song.artists is List)
                              ? (song.artists as List)
                              .map((a) => a.toString())
                              .join(', ')
                              : (song.artists ?? ''),
                          style: const TextStyle(color: Colors.grey),
                        ),

                        // ♥ button calls the new provider method
                        trailing: IconButton(
                          icon: const Icon(Icons.favorite, color: Colors.red),
                          onPressed: () async {
                            // Immediately update UI and refresh from server
                            await context
                                .read<FavoritesStateProvider>()
                                .removeFavoriteAndRefresh(song.id);
                          },
                        ),

                        // Play song on tap
                          onTap: () async {
                            try {
                              final playerState = Provider.of<PlayerStateProvider>(
                                context,
                                listen: false,
                              );

                              // Set the favorite playlist first with the selected song index
                              await playerState.setFavoritePlaylist(
                                songs,
                                startIndex: index,
                              );

                              // Ensure mini player is visible
                              await playerState.setMiniPlayerVisibility(true);

                              debugPrint('Playing favorite song: ${song.title}');
                            } catch (e, stackTrace) {
                              debugPrint('Error playing favorite song: $e');
                              debugPrint('StackTrace: $stackTrace');

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error playing song: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                      );
                    },
                  ),
                );
              },
            ),
          ),

         // Mini player pinned to bottom
          const Align(
            alignment: Alignment.bottomCenter,
            child: MiniPlayer(),
          ),
        ],
      ),
    );

  }
}
