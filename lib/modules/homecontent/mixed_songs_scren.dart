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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = Provider.of<MixedSongProvider>(context, listen: false);
    playlist = provider.getPlaylistById(widget.playlistId);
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
          padding: const EdgeInsets.all(16),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            return GestureDetector(
              onTap: () async{
                final appState = Provider.of<PlayerStateProvider>(context, listen: false);
                await appState.setMixedSong(songs, startIndex: index);
                await appState.playSong(index);

                // TODO: Play song using your audio player
                print("Play song: ${song.title}");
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
                        errorBuilder: (_, __, ___) =>
                            Container(width: 60, height: 60, color: Colors.grey),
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
                            song.artists.map((a) => a.artistName).join(", "),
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
}
