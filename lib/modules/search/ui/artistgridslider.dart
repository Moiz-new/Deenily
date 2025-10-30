import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/app_state_provider.daet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../Core/Constant/app_color.dart';
import '../../../Core/utils/colorloader.dart';
import '../../../provider/artists_provider.dart';
import '../../search/ui/artist_songs_screen.dart';

class ArtistGridSlider extends StatefulWidget {
  const ArtistGridSlider({Key? key}) : super(key: key);

  @override
  State<ArtistGridSlider> createState() => _ArtistGridSliderState();
}

class _ArtistGridSliderState extends State<ArtistGridSlider> {
  @override
  void initState() {
    super.initState();
    // Fetch artists when screen loads
    Future.microtask(() => context.read<ArtistsProvider>().fetchArtists(context.read<AuthStateProvider>()
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Consumer<ArtistsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: ColorChangingLoader());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Text(
                provider.errorMessage!,
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          final artists = provider.artistsResponse?.artists ?? [];
          if (artists.isEmpty) {
            return const Center(
              child: Text(
                'No artists found.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          // Paginate in groups of 4 (2x2 grid per page)
          final List<List<int>> pages = [];
          for (int i = 0; i < artists.length; i += 4) {
            final end = (i + 4 < artists.length) ? i + 4 : artists.length;
            pages.add(List.generate(end - i, (j) => i + j));
          }

          return PageView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: pages.length,
            itemBuilder: (context, pageIndex) {
              final indices = pages[pageIndex];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildArtistCard(indices, 0, artists)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildArtistCard(indices, 1, artists)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildArtistCard(indices, 2, artists)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildArtistCard(indices, 3, artists)),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// Single artist card with tap to navigate
  Widget _buildArtistCard(List<int> indices, int slot, List artists) {
    if (slot >= indices.length) return const SizedBox.shrink();
    final artist = artists[indices[slot]];

    return GestureDetector(
      onTap: () {
        // Set the selected artist in provider if needed
        context.read<ArtistsProvider>().setSelectedArtist(artist);

        // Navigate to artist songs screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ArtistSongsScreen(artist: artist,),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: AppColor.grey_button,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Image.network(
                artist.profileImage.isNotEmpty
                    ? artist.profileImage
                    : 'https://via.placeholder.com/50',
                height: 60,
                width: 50,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 60,
                  width: 50,
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.person, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                artist.artistname,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
