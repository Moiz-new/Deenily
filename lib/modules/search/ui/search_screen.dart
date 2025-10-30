import 'package:deenily/modules/search/ui/allartists_screen.dart';
import 'package:deenily/modules/search/ui/searchsongscreen.dart';
import 'package:flutter/material.dart';
import '../../../Core/Constant/app_color.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../../provider/tagsongs_provider.dart';
import 'artistgridslider.dart';
import '../../homecontent/tagsongsscreen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox.shrink(),
        title: Text(
          AppLocalizations.of(context)!.search,
          style: const TextStyle(
              fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColor.backgound_u, AppColor.backgound_l],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //   Search Field
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => const SongsScreen(autoFocus: true),
                      transitionDuration: const Duration(milliseconds: 0), // 👈 instant transition
                      reverseTransitionDuration: const Duration(milliseconds: 0),
                      transitionsBuilder: (_, animation, __, child) {
                        return FadeTransition(
                          opacity: animation,
                          child: child,
                        );
                      },
                    ),
                  );
                },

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
                      Text(
                        AppLocalizations.of(context)!.searchsongs,
                        style: const TextStyle(color: Colors.white54, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              //  Topics section
              Text(
                AppLocalizations.of(context)!.topic,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 10),

              Consumer<DashboardProvider>(
                builder: (context, dashboardProvider, _) {
                  if (dashboardProvider.dashboardData == null &&
                      !dashboardProvider.isLoading) {
                    Future.microtask(() => dashboardProvider.fetchDashboardTags());
                  }

                  if (dashboardProvider.isLoading) {
                    return const SizedBox(
                      height: 40,
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    );
                  }

                  final tags = dashboardProvider.dashboardData?.tags ?? [];
                  if (tags.isEmpty) {
                    return const SizedBox(
                      height: 40,
                      child: Center(
                        child: Text("No tags found",
                            style: TextStyle(color: Colors.white70)),
                      ),
                    );
                  }

                  return SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: tags.length,
                      itemBuilder: (context, index) {
                        final tag = tags[index];
                        return GestureDetector(
                          onTap: () {
                            dashboardProvider.selectTag(tag);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => Tagsongsscreen(tag: tag),
                              ),
                            );
                          },
                          child: _buildCategoryContainer(tag.tag ?? 'Unknown'),
                        );
                      },
                    ),
                  );
                },
              ),

              const SizedBox(height: 10),

              // Related Artist
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.relatedartist,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AllArtistsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 16,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 10),
              const SizedBox(height: 180, child: ArtistGridSlider()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryContainer(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    margin: const EdgeInsets.only(right: 8),
    decoration: BoxDecoration(
      color: AppColor.button_background_color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Center(
      child: Text(label, style: const TextStyle(color: Colors.white)),
    ),
  );
}
