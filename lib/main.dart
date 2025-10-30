import 'package:audio_service/audio_service.dart';
import 'package:deenily/Core/controller/language_change_controller.dart';
import 'package:deenily/provider/ArtistStateProvider.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/FavoritesStateProvider.dart';
import 'package:deenily/provider/NewAdProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/SongsStateProvider.dart';
import 'package:deenily/provider/albums_provider.dart';
import 'package:deenily/provider/app_state_provider.daet.dart' hide AuthMethod;
import 'package:deenily/provider/artists_provider.dart';
import 'package:deenily/provider/following_artist_provider.dart';
import 'package:deenily/provider/homecontent_provder.dart';
import 'package:deenily/provider/mixedsong_provider.dart';
import 'package:deenily/provider/playlist_provider.dart';
import 'package:deenily/provider/searchprovider.dart';
import 'package:deenily/provider/tagsongs_provider.dart';
import 'package:deenily/provider/terms_fqs_provider.dart';
import 'package:deenily/provider/trandingsongs_provider.dart';
import 'package:deenily/screens/home_screen.dart';
import 'package:deenily/screens/language_choose_screen.dart';
import 'package:deenily/screens/splash_one.dart';
import 'package:deenily/services/api_services/ablums_apiservice.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Core/services/myaudiohandler.dart';
import 'Core/services/player_servicee.dart';
import 'firebase_options.dart';
import 'modules/auth/ui/login_screen.dart';
import 'modules/auth/ui/onboarding.dart';
import 'modules/auth/ui/otp_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
late final PlayerServicee playerService;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load the saved language code before the app starts
  final prefs = await SharedPreferences.getInstance();
  final savedCode = prefs.getString('language_code') ?? 'en';
  final initialLocale = Locale(savedCode);

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.deenily.channel.audio',
    androidNotificationChannelName: 'Music Playback',
    androidNotificationOngoing: true,
  );
  playerService = PlayerServicee();

  //  Initialize AudioService for Bluetooth buttons & lockscreen
  //  audioHandler = await AudioService.init(
  //    builder: () => MyAudioHandler(),
  //    config: const AudioServiceConfig(
  //      androidResumeOnClick: true,
  //      androidNotificationChannelId: 'com.deenily.channel.audio',
  //      androidNotificationChannelName: 'Music Playback',
  //      androidStopForegroundOnPause: true,
  //    ),
  //  );

  // Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Permission.storage.request();
  await Permission.notification.request();
  await Permission.audio.request();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthStateProvider()..init()),
        ChangeNotifierProvider(create: (_) => PlayerStateProvider()),
        ChangeNotifierProvider(create: (_) => SongsStateProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesStateProvider()),
        ChangeNotifierProvider(create: (_) => ArtistStateProvider()),
        ChangeNotifierProvider(
          create: (_) => LanguageChangeController(initialLocale: initialLocale),
        ),
        ChangeNotifierProvider(create: (_) => AlbumsProvider(ApiClient())),
        ChangeNotifierProvider(create: (_) => ArtistsProvider()),
        ChangeNotifierProvider(create: (_) => PlaylistProvider()),
        ChangeNotifierProvider(create: (_) => FollowingArtistProvider()),
        ChangeNotifierProvider(create: (_) => AdProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => TrendingProvider()),
        ChangeNotifierProvider(create: (_) => TermsConditionProvider()),
        ChangeNotifierProvider(create: (_) => Searchprovider()),
        ChangeNotifierProvider(create: (_) => MixedSongProvider()),
        ChangeNotifierProvider(create: (_) => HomeContentProvider()),
        ChangeNotifierProvider(create: (_) => AdProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthStateProvider, LanguageChangeController>(
      builder: (context, appState, languageController, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: languageController.appLocale,
          supportedLocales: const [Locale('en'), Locale('ur'), Locale('ar')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: _buildHomeScreen(appState),
        );
      },
    );
  }

  Widget _buildHomeScreen(AuthStateProvider appState) {
    // 1️ Splash screen first
    if (appState.showSplash) {
      return const SplashOne();
    }

    // 2⃣ Language not selected yet
    if (!appState.languageSelected) {
      return const LanguageChooseScreen();
    }

    // 3️ User logged in?
    if (appState.isLoggedIn) {
      // onboarding done?
      if (appState.onboardingCompleted) {
        return const HomeScreen();
      } else {
        return const Onboarding();
      }
    }

    // 4️ Phone auth selected but not logged in yet
    if (appState.authMethod == AuthMethod.phone && !appState.isLoggedIn) {
      return const OtpScreen(mobile: 'mobile', language: '');
    }

    // 5️ Default: login screen
    return LoginScreen(language: "");
  }
}
