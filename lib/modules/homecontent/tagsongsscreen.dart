import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../models/dashboard_tagmodel.dart';
import '../../screens/mini_player.dart';

class Tagsongsscreen extends StatefulWidget {
  final TagData tag;
  const Tagsongsscreen({super.key, required this.tag});

  @override
  State<Tagsongsscreen> createState() => _TagsongsscreenState();
}

class _TagsongsscreenState extends State<Tagsongsscreen> {
  final ScrollController _scrollController = ScrollController();
  final int _pageSize = 10;

  late List<SongData> _allSongs;
  final List<SongData> _visibleSongs = [];
  int _currentPage = 0;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _allSongs = widget.tag.songs ?? [];
    _loadMoreSongs(); // initial 10
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMore) {
      _loadMoreSongs();
    }
  }

  Future<void> _loadMoreSongs() async {
    if (_isLoadingMore || !_hasMore) return;

    setState(() => _isLoadingMore = true);

    await Future.delayed(const Duration(milliseconds: 300));

    final start = _currentPage * _pageSize;
    final end = start + _pageSize;

    if (start >= _allSongs.length) {
      setState(() {
        _isLoadingMore = false;
        _hasMore = false;
      });
      return;
    }

    final newItems = _allSongs.sublist(
      start,
      end > _allSongs.length ? _allSongs.length : end,
    );

    setState(() {
      _visibleSongs.addAll(newItems);
      _currentPage++;
      _isLoadingMore = false;
      if (_visibleSongs.length >= _allSongs.length) {
        _hasMore = false;
      }
    });

    if (_hasMore && _scrollController.hasClients) {
      // Schedule a microtask to check after the build finishes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.position.maxScrollExtent == 0 && !_isLoadingMore) {
          _loadMoreSongs();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<PlayerStateProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
        ),
        centerTitle: true,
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
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColor.backgound_u, AppColor.backgound_l],
          ),
        ),
        child: _visibleSongs.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(12),
          itemCount: _visibleSongs.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            // Show loader at end
            if (index == _visibleSongs.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child:
                  CircularProgressIndicator(color: Colors.white),
                ),
              );
            }

            final song = _visibleSongs[index];
            return GestureDetector(
              onTap: () async {
                await appState.setTagPlaylist(_allSongs, startIndex: index);
              },
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    song.coverImage ?? '',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey,
                    ),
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
                  song.artists
                      ?.map((a) => a.artistname)
                      .join(', ') ??
                      'Unknown Artist',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12),
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
