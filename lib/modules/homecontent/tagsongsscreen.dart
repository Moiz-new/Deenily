import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../models/dashboard_tagmodel.dart';
import '../../provider/app_state_provider.daet.dart';
import '../../screens/audioplayer_screen.dart';
import '../../screens/mini_player.dart';

class Tagsongsscreen extends StatefulWidget {
  final TagData tag;
  const Tagsongsscreen({super.key, required this.tag});

  @override
  State<Tagsongsscreen> createState() => _TagsongsscreenState();
}

class _TagsongsscreenState extends State<Tagsongsscreen> {
  @override
  Widget build(BuildContext context) {
    final songs = widget.tag.songs ?? [];
    final appState = context.read<PlayerStateProvider>();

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
          widget.tag.tag ?? 'Songs',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColor.backgound_u, AppColor.backgound_l],
          ),
        ),
        child: songs.isEmpty
            ? const Center(
          child: Text(
            'No songs found',
            style: TextStyle(color: Colors.white70),
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: songs.length,
          itemBuilder: (context, index) {
            final song = songs[index];
            return GestureDetector(
              onTap: () async {
                await appState.setTagPlaylist(songs);
                await appState.playSong(index);

                // Play song using your AppStateProvider player logic
                // await appProvider.setAllSongsPlaylist(
                //   songs.map((e) => e.toNowPlayingSong()).toList(),
                //   startIndex: index,
                // );
                // await appProvider.playSong(index);

                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder: (_) => const AudioPlayerScreen(),
                //   ),
                // );
              },
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    song.coverImage ?? '',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(width: 60, height: 60, color: Colors.grey),
                  ),
                ),
                title: Text(
                  song.title ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  song.artists?.map((a) => a.artistname).join(', ') ?? 'Unknown Artist',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                // trailing: const Icon(Icons.play_arrow, color: Colors.white),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
