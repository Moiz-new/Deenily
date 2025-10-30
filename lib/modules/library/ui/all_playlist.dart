import 'package:flutter/material.dart';
import 'package:deenily/l10n/app_localizations.dart';
import '../../../Core/Constant/app_color.dart';

class AllPlaylist extends StatefulWidget {
  const AllPlaylist({super.key});

  @override
  State<AllPlaylist> createState() => _AllPlaylistState();
}

class _AllPlaylistState extends State<AllPlaylist> {


// Playlist data list
  final List<Map<String, dynamic>> playlists = [
    {"title": "Vacation List", "songs": 165},
    {"title": "Mood change list", "songs": 16},
    {"title": "High pressures", "songs": 62},
    {"title": "Piano only", "songs": 165},
    {"title": "Lovable", "songs": 165},
    {"title": "Fast Pace", "songs": 165},
    {"title": "Dynamo", "songs": 165},
    {"title": "My Collection", "songs": 165},
    {"title": "Couple Songs", "songs": 165},
  ];
  final TextEditingController playlist_controller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.black, // background color
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Navigator.pop(context);
        }, icon: Icon(Icons.arrow_back_ios,size: 16,color: Colors.white,)),
        backgroundColor:AppColor.backgound_u,// gradient can be added later
        title: const Text("All Playlist",
          style: TextStyle(color: Colors.white,
            fontWeight:   FontWeight.bold,
          ),
        ),
        centerTitle: true,
        // actions:  [
        //   Padding(
        //     padding: EdgeInsets.only(right: 15),
        //     child: Center(
        //       child: TextButton(onPressed:(){},
        //           child: Text('Add songs',
        //             style: TextStyle(
        //               fontSize: 16,
        //               color: AppColor.text_color,
        //               fontWeight: FontWeight.bold,
        //             ),
        //
        //           )),
        //     ),
        //   )
        // ],
      ),
      body:
      Container(
        height: double.infinity,
        width: double.infinity,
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
        child:
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Playlist count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "${playlists.length} Playlists",
                    style: const TextStyle(
                      color: AppColor.text_color,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(onPressed: (){

                    showDialog(
                      context: context,
                      builder: (context) {
                        return _showdilogbox(
                          // onAdd: (playlistName) {
                          //   // yahan aapko playlistName mil jayega
                          //   print('New playlist: $playlistName');
                          // },
                        );
                      },
                    );


                  }, child: Row(children: [
                    Icon(Icons.add,color: Colors.white,size: 18,),
                    SizedBox(width: 5,),
                    Text('Add Playlist',
                      style: const TextStyle(
                        color: AppColor.text_color,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),


                  ],))
                ],
              ),
              const SizedBox(height: 10),

              // Playlist ListView
              Expanded(
                child: ListView.builder(
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final playlist = playlists[index];
                    return ListTile(
                      leading: const Icon(
                        Icons.queue_music,
                        color: AppColor.text_color,
                        size: 28,
                      ),
                      title: Text(
                        playlist['title'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        "${playlist['songs']} Songs",
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 13,
                        ),
                      ),
                      onTap: () {
                        // Handle tap
                        print("Tapped on ${playlist['title']}");
                      },
                    );
                  },
                ),
              )

            ],
          ),
        ),
      ),


    );
  }



  Widget _showdilogbox(){
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColor.add_playlist,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
            AppLocalizations.of(context)!.playlistname,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: playlist_controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.library_music,color: Colors.white,),
                hintText: AppLocalizations.of(context)!.typename,
                hintStyle: TextStyle(color: Colors.white70),
                filled: true,
                fillColor:  AppColor.grey_button,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            SizedBox(height: 15,),
            Divider(height: 2,
            color: Colors.white,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:  Text(
                    AppLocalizations.of(context)!.cancel,
                    style: TextStyle(color: Colors.white70),
                  ),
                ),    const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    if (playlist_controller.text.trim().isNotEmpty) {
                      // widget.onAdd(playlist_controller.text.trim());
                      Navigator.pop(context);
                    }
                  },
                  child:  Text(
                    AppLocalizations.of(context)!.addlist,
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
               
              ],
            ),
          ],
        ),
      ),
    );
  }
}



