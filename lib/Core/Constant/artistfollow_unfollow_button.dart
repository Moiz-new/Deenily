// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:deenily/provider/artists_provider.dart';
// import 'package:deenily/provider/app_state_provider.daet.dart';
//
// class FollowButton extends StatelessWidget {
//   final String artistId;
//
//   const FollowButton({super.key, required this.artistId});
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer2<ArtistsProvider, AppStateProvider>(
//       builder: (context, artistsProvider, appState, _) {
//         final artist = artistsProvider.getArtistById(artistId);
//         final isFollowed = artist?.isFollowed ?? false;
//
//         return IconButton(
//           icon: Icon(
//             isFollowed ? Icons.check : Icons.add,
//             color: isFollowed ? Colors.green : Colors.grey,
//           ),
//           onPressed: () async {
//             await artistsProvider.toggleFollowArtist(artistId, appState);
//           },
//         );
//       },
//     );
//   }
// }
