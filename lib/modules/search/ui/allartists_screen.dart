import 'package:deenily/Core/Constant/app_color.dart';
import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/app_state_provider.daet.dart';
import 'package:deenily/provider/artists_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../search/ui/artist_songs_screen.dart';

class AllArtistsScreen extends StatefulWidget {
  const AllArtistsScreen({Key? key}) : super(key: key);

  @override
  State<AllArtistsScreen> createState() => _AllArtistsScreenState();
}

class _AllArtistsScreenState extends State<AllArtistsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<ArtistsProvider>().fetchArtists(context.read<AuthStateProvider>()));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:  Text(
          AppLocalizations.of(context)!.allartist,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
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
        child: Consumer<ArtistsProvider>(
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

            final allArtists = provider.artistsResponse?.artists ?? [];

            // Filter artists according to search query
            final searchQuery = _searchController.text.trim().toLowerCase();
            final artists = searchQuery.isEmpty
                ? allArtists
                : allArtists
                .where((artist) => artist.artistname.toLowerCase().contains(searchQuery))
                .toList();

            return Column(
              children: [
                // 🔍 Custom Styled Search Bar
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColor.grey_button,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.white54),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            focusNode: _focusNode,
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(color: Colors.white),
                            cursorColor: Colors.white,
                            decoration:  InputDecoration(
                              border: InputBorder.none,
                              hintText:
                             AppLocalizations.of(context)!.searchartists,
                              hintStyle: TextStyle(color: Colors.white54),
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            child: const Icon(Icons.clear, color: Colors.white54),
                          ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: artists.isEmpty
                      ? const Center(
                    child: Text(
                      'No artists found.',
                      style: TextStyle(color: Colors.white),
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: artists.length,
                    itemBuilder: (context, index) {
                      final artist = artists[index];

                      return GestureDetector(
                        onTap: () {
                          provider.setSelectedArtist(artist);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ArtistSongsScreen(artist: artist),
                            ),
                          );
                        },
                        child: Container(
                          height: 70,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColor.grey_button,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(30),
                              child: Image.network(
                                artist.profileImage.isNotEmpty
                                    ? artist.profileImage
                                    : 'https://via.placeholder.com/60',
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey.shade800,
                                  child: const Icon(Icons.person, color: Colors.white),
                                ),
                              ),
                            ),
                            title: Text(
                              artist.artistname,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.chevron_right, color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
