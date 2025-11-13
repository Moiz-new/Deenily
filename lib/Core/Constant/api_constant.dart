class ApiConstant {
  static const String baseUrl = 'https://api.deenily.com/api/';



  // Auth Endpoints
  static const String sendOtp = 'auth/register';
  static const String verifyOtp = 'auth/verifyotp';

  //profile Endpoints
 static const String getProfile = 'auth/profile';
 static const String updateProfile = 'auth/updateprofile';
 static const String deleteAccount = 'auth/deleteaccount';
 static const String termandcondtion = 'auth/termscondition';
 static const String privacyPolicy = 'auth/privacyPolicy';
 static const String faqs = 'auth/fandq';

 //songs
  static const String allsongs = 'song/getsongs';
  static const String addfav = 'song/favorite';
  static const String allfav = 'song/favoritesongs';
  static const String removefav = 'song/favorite';
  static const String tagsongs = 'dashboard/get-tags';


  //Albums
  static const String getalbums = 'album/getalbum';

  //Artist
  static const String getartist = 'artist/getartists';
  static const String followArtist = 'follow';
  static const String unFollowArtist = 'unfollow';
  static const String userFollowing = 'user/following';


  //Playlist
 static const String createPlaylist ='playlist/createplaylist';
 static const String userPlaylist ='playlist/user';
 static const String deletePlaylist ='playlist/';
 static const String addsongtoplaylist ='playlist/';


 //Ads
  static const String adsEndpoint ='ad/getuserads';


  //Tranding songs
  static const String trandingSongs ='trending/gettrending';


  //Serach
  static const String searchsongs ='auth/songsfilter';
  static const String mixedsong ='mixedsong/get';





}