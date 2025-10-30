import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/screens/mini_player.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../l10n/app_localizations.dart';
import '../../provider/albums_provider.dart';
import '../homecontent/albums_songs_screen.dart';

class AlbumsList extends StatelessWidget {
  const AlbumsList({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    //  backgroundColor: Colors.black, // optional for theme match
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColor.backgound_u,
        title: Text('All Albums',
         // AppLocalizations.of(context)!.allsongs,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: 
      Container(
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
            Expanded(child:  Consumer<AlbumsProvider>(
              builder: (context, albumsProvider, _) {
                if (albumsProvider.isLoading) {
                  return const Center(child: ColorChangingLoader());
                }

                if (albumsProvider.errorMessage != null) {
                  return Center(child: Text(albumsProvider.errorMessage!));
                }

                final albums = albumsProvider.albums;

                if (albums.isEmpty) {
                  return const Center(child: Text('No albums available'));
                }

                return ListView.builder(
                  itemCount: albums.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    final album = albums[index];

                    return GestureDetector(
                      onTap: () {
                        albumsProvider.setSelectedAlbum(album);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AlbumsSongsScreen(),
                          ),
                        );
                      },
                      child: Container(
                        height: 70,
                        width: MediaQuery.of(context).size.width * 0.95, // 95% of screen width
                        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                        decoration: BoxDecoration(color: AppColor.grey_button,
                        borderRadius: BorderRadius.circular(10)
                        ),
                        child: Center(
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.network(
                                album.coverImage ?? 'https://via.placeholder.com/100',
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                const Icon(Icons.broken_image, color: Colors.white),
                              ),
                            ),
                            title: Text(
                              album.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),

                            trailing: const Icon(Icons.chevron_right, color: Colors.white),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),)
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
     
    );
  }
}
