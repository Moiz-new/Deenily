// // lib/modules/homecontent/all_songs_screen.dart
// import 'package:deenily/Core/utils/colorloader.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_gen/gen_l10n/app_localizations.dart';
// import 'package:provider/provider.dart';
//
// import '../../Core/Constant/app_color.dart';
// import '../../models/songs_model.dart';
// import '../../provider/app_state_provider.daet.dart';
// import '../../screens/audioplayer_screen.dart';
// import '../../screens/mini_player.dart';
//
// class AllSongsScreen extends StatefulWidget {
//   const AllSongsScreen({super.key});
//
//   @override
//   State<AllSongsScreen> createState() => _AllSongsScreenState();
// }
//
// class _AllSongsScreenState extends State<AllSongsScreen> {
//   @override
//   Widget build(BuildContext context) {
//     final appState = context.watch<AppStateProvider>();
//     final songs = appState.playerService.getSongs;
//
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           onPressed: () => Navigator.pop(context),
//           icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
//         ),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: AppColor.backgound_u,
//         title: Text(
//           AppLocalizations.of(context)!.allsongs,
//           style: const TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     AppColor.backgound_u,
//                     AppColor.backgound_l,
//                   ],
//                 ),
//               ),
//               child: appState.allSongsLoading
//                   ? const Center(child: ColorChangingLoader())
//                   : ListView.separated(
//                 padding: const EdgeInsets.all(12),
//                 itemCount: songs.length,
//                 separatorBuilder: (_, __) =>
//                 const Divider(color: Colors.grey),
//                 itemBuilder: (context, index) {
//                   final Song song = songs[index];
//                   final bool isFav =
//                   appState.isFavorite(song.id); // ✅ check favorite
//                   final bool favLoading =
//                   appState.isFavoriteLoading(song.id);
//
//                   return ListTile(
//                     contentPadding: const EdgeInsets.symmetric(
//                         vertical: 6, horizontal: 12),
//                     leading: ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.network(
//                         song.coverImage,
//                         width: 60,
//                         height: 60,
//                         fit: BoxFit.cover,
//                         errorBuilder: (_, __, ___) => Container(
//                             color: Colors.grey,
//                             width: 60,
//                             height: 60),
//                       ),
//                     ),
//                     title: Text(
//                       song.title,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     subtitle: Text(
//                       song.artists.isNotEmpty
//                           ? song.artists
//                           : "Unknown Artist",
//                       style: const TextStyle(
//                           color: Colors.grey, fontSize: 12),
//                     ),
//                     // trailing: favLoading
//                     //     ? const SizedBox(
//                     //   width: 24,
//                     //   height: 24,
//                     //   child: CircularProgressIndicator(
//                     //     strokeWidth: 2,
//                     //     color: Colors.white,
//                     //   ),
//                     // )
//                     //     : IconButton(
//                     //   icon: Icon(
//                     //     isFav
//                     //         ? Icons.favorite
//                     //         : Icons.favorite_border,
//                     //     color: isFav
//                     //         ? Colors.redAccent
//                     //         : Colors.white,
//                     //   ),
//                     //   onPressed: () async {
//                     //     // ✅ Toggle / remove favorite
//                     //     if (isFav) {
//                     //       await appState.removeFavoriteSong(song.id);
//                     //     } else {
//                     //       await appState.toggleFavoriteSong(song.id);
//                     //     }
//                     //   },
//                     // ),
//                     onTap: () async {
//                       // ✅ Set playlist in Provider and play
//                       await appState.playerService.setPlaylist(songs, startIndex: index);
//                       await appState.playerService.playSong(index);
//
//                       if (!mounted) return;
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => const AudioPlayerScreen(),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ),
//           const MiniPlayer(),
//         ],
//       ),
//     );
//   }
// }
