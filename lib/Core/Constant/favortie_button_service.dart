import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/provider/FavoritesStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/app_state_provider.daet.dart';


class FavoriteButton extends StatelessWidget {
  final String songId;

  const FavoriteButton({Key? key, required this.songId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesStateProvider>(
      builder: (context, appState, _) {
        final isFav = appState.isFavorite(songId);
        final isLoading = appState.isFavoriteLoading(songId);

        return IconButton(
          icon: isLoading
              ? const SizedBox(
            width: 24,
            height: 24,
            child: ColorChangingLoader(),
          )
              : Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.red : Colors.grey,
          ),
          onPressed: () async {
            try {
              if (isFav) {
                await context.read<FavoritesStateProvider>().removeFavoriteAndRefresh(songId);
              } else {
                await appState.toggleFavoriteSong(songId);
              }
            } catch (e) {
              debugPrint('Failed to update favorite: $e');
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to update favorite')),
              );
            }
          },

        );
      },
    );
  }
}
