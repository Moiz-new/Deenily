import 'package:deenily/Core/controller/language_change_controller.dart';
import 'package:deenily/provider/ArtistStateProvider.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/FavoritesStateProvider.dart';
import 'package:deenily/provider/NewAdProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/provider/SongsStateProvider.dart';
import 'package:deenily/provider/ads_provider.dart';
import 'package:deenily/provider/albums_provider.dart';
import 'package:deenily/provider/artists_provider.dart';
import 'package:deenily/provider/delete_provider.dart';
import 'package:deenily/provider/following_artist_provider.dart';
import 'package:deenily/provider/homecontent_provder.dart';
import 'package:deenily/provider/mixedsong_provider.dart';
import 'package:deenily/provider/playlist_provider.dart';
import 'package:deenily/provider/privacy_policy_provider.dart';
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

import 'Core/services/player_servicee.dart';
import 'firebase_options.dart';
import 'modules/auth/ui/login_screen.dart';
import 'modules/auth/ui/otp_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
late final PlayerServicee playerService;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved language code
  final prefs = await SharedPreferences.getInstance();
  final savedCode = prefs.getString('language_code') ?? 'en';
  final initialLocale = Locale(savedCode);

  // Init audio background (don’t persist forever)
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.deenily.channel.audio',
    androidNotificationChannelName: 'Music Playback',
    androidNotificationOngoing: false, // 🔥 ensures it stops when closed
  );

  playerService = PlayerServicee();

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
        ChangeNotifierProvider(create: (_) => AdProvider()),

        ChangeNotifierProvider(create: (_) => AlbumsProvider(ApiClient())),
        ChangeNotifierProvider(create: (_) => ArtistsProvider()),
        ChangeNotifierProvider(create: (_) => PlaylistProvider()),
        ChangeNotifierProvider(create: (_) => FollowingArtistProvider()),
        ChangeNotifierProvider(create: (_) => NewAdProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => TrendingProvider()),
        ChangeNotifierProvider(create: (_) => TermsConditionProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => MixedSongProvider()),
        ChangeNotifierProvider(create: (_) => HomeContentProvider()),
        ChangeNotifierProvider(create: (_) => DeleteAccountProvider()),
        ChangeNotifierProvider(create: (_) => PrivacyPolicyProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

// ✅ Stateful MyApp to track lifecycle
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    debugPrint('📱 AppLifecycleState changed: $state');

    switch (state) {
      case AppLifecycleState.resumed:
        debugPrint('▶️ App resumed — keep playback running');
        break;

      case AppLifecycleState.inactive:
        debugPrint('⏸ App inactive — do nothing');
        break;

      case AppLifecycleState.paused:
        debugPrint('🌙 App in background — music keeps playing');
        break;

      case AppLifecycleState.hidden:
        debugPrint('🙈 App hidden — keep playing (still running in background)');
        break;

      case AppLifecycleState.detached:
        try {
          debugPrint('🛑 App detached — stopping player service');
          await playerService.stopAndDisposeOnAppClose();
        } catch (e) {
          debugPrint('⚠️ Error stopping audio on detach: $e');
        }
        break;
    }
  }



  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthStateProvider, LanguageChangeController>(
      builder: (context, appState, languageController, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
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
    if (appState.showSplash) return const SplashOne();
    if (!appState.languageSelected) return const LanguageChooseScreen();
    if (appState.isLoggedIn) {
      return const HomeScreen();
    }
    if (appState.authMethod == AuthMethod.phone && !appState.isLoggedIn) {
      return const OtpScreen(mobile: 'mobile', language: '');
    }
    return LoginScreen(language: "");
  }
}
