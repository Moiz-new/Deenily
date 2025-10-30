import 'package:deenily/modules/homecontent/albums_songs_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/albums_provider.dart';

class AlbumsCarousel extends StatelessWidget {
  const AlbumsCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AlbumsProvider>(
      builder: (context, albumsProvider, _) {
        if (albumsProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (albumsProvider.errorMessage != null) {
          return Center(child: Text(albumsProvider.errorMessage!));
        }

        final albums = albumsProvider.albums;
        if (albums.isEmpty) {
          return const Center(child: Text('No albums available'));
        }

        return SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: albums.length,
          //  padding: const EdgeInsets.symmetric(horizontal: 8.0),
            itemBuilder: (context, index) {
              final album = albums[index];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        albumsProvider.setSelectedAlbum(album);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AlbumsSongsScreen(),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: 160, // fixed size instead of AspectRatio
                        height: 160,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            album.coverImage ??
                                'https://via.placeholder.com/150',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 150,
                      child: Text(
                        album.title,
                        textAlign: TextAlign.start,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
