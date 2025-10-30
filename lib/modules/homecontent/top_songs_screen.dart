import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../provider/app_state_provider.daet.dart';
import '../../provider/trandingsongs_provider.dart';
import '../../screens/audioplayer_screen.dart';

class TopSongsScreen extends StatelessWidget {
  const TopSongsScreen({super.key});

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
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: AppColor.backgound_u,
          elevation: 0,
        ),
        body: Container(
          height: double.infinity,
          width: double.infinity,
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
                  child: Text('No trending songs found', style: TextStyle(color: Colors.white)),
                );
              }

              // Show all songs on this screen
              final displaySongs = songs;

              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: displaySongs.length,
                itemBuilder: (context, index) {
                  final song = displaySongs[index];
                  final artistNames  = song.artists.map((a) => a.artistName).join(', ');

                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        song.coverImage,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(
                      song.title,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(artistNames, style: const TextStyle(color: Colors.white70)),
                   // trailing: const Icon(Icons.play_arrow, color: Colors.white),
                    onTap: () {
                      final appState = Provider.of<PlayerStateProvider>(context, listen: false);
                      final trendingSongs = provider.trendingData?.songs ?? []; // use provider here
                      appState.setTrendingPlaylist(trendingSongs, startIndex: index);
                      appState.playSong(index);

                      // Navigator.push(
                      //   context,
                      //   MaterialPageRoute(
                      //     builder: (_) => AudioPlayerScreen(),
                      //   ),
                      // );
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
}
