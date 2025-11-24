import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
    Locale('ur'),
  ];

  /// No description provided for @deenily.
  ///
  /// In en, this message translates to:
  /// **'Deenily'**
  String get deenily;

  /// No description provided for @reverttotrutth.
  ///
  /// In en, this message translates to:
  /// **'Revert to truth'**
  String get reverttotrutth;

  /// No description provided for @number.
  ///
  /// In en, this message translates to:
  /// **'Enter Phone Number'**
  String get number;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @googlecontinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googlecontinue;

  /// No description provided for @bycontinue.
  ///
  /// In en, this message translates to:
  /// **'By continue you agree to our'**
  String get bycontinue;

  /// No description provided for @termandcondition.
  ///
  /// In en, this message translates to:
  /// **'Term & Conditions'**
  String get termandcondition;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @enternumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get enternumber;

  /// No description provided for @fullnumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be at least 10 digits'**
  String get fullnumber;

  /// No description provided for @otpsend.
  ///
  /// In en, this message translates to:
  /// **'OTP Sent Successfully'**
  String get otpsend;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @otpverification.
  ///
  /// In en, this message translates to:
  /// **'Otp Verification'**
  String get otpverification;

  /// No description provided for @enterotp.
  ///
  /// In en, this message translates to:
  /// **'Enter Otp'**
  String get enterotp;

  /// No description provided for @codesent.
  ///
  /// In en, this message translates to:
  /// **'An 4 digit code has been sent to '**
  String get codesent;

  /// No description provided for @verifyotp.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyotp;

  /// No description provided for @pleaseenterotp.
  ///
  /// In en, this message translates to:
  /// **'Please enter the OTP'**
  String get pleaseenterotp;

  /// No description provided for @otpmust4digit.
  ///
  /// In en, this message translates to:
  /// **'OTP must be 4 digits'**
  String get otpmust4digit;

  /// No description provided for @otpverff.
  ///
  /// In en, this message translates to:
  /// **'OTP verification failed '**
  String get otpverff;

  /// No description provided for @unknownArtist.
  ///
  /// In en, this message translates to:
  /// **'Unknown Artist'**
  String get unknownArtist;

  /// No description provided for @unknownArtistDescription.
  ///
  /// In en, this message translates to:
  /// **'Used when artist name is missing'**
  String get unknownArtistDescription;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @topsongs.
  ///
  /// In en, this message translates to:
  /// **'Top Songs'**
  String get topsongs;

  /// No description provided for @trendingsongs.
  ///
  /// In en, this message translates to:
  /// **'Trending Songs'**
  String get trendingsongs;

  /// No description provided for @mixedforyou.
  ///
  /// In en, this message translates to:
  /// **'Newly Added'**
  String get mixedforyou;

  /// No description provided for @allsongs.
  ///
  /// In en, this message translates to:
  /// **'All Songs'**
  String get allsongs;

  /// No description provided for @albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get albums;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchsongs.
  ///
  /// In en, this message translates to:
  /// **'Search song..'**
  String get searchsongs;

  /// No description provided for @topic.
  ///
  /// In en, this message translates to:
  /// **'Topic#'**
  String get topic;

  /// No description provided for @relatedartist.
  ///
  /// In en, this message translates to:
  /// **'Related Artist'**
  String get relatedartist;

  /// No description provided for @realtedshops.
  ///
  /// In en, this message translates to:
  /// **'Related Shops'**
  String get realtedshops;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @miniplayer.
  ///
  /// In en, this message translates to:
  /// **'Mini Player'**
  String get miniplayer;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email : '**
  String get email;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Langauge'**
  String get language;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Term & Conditions'**
  String get terms;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqs;

  /// No description provided for @deleteaccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteaccount;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @onboard2.
  ///
  /// In en, this message translates to:
  /// **'Love for your country (patriotism) is part of your faith'**
  String get onboard2;

  /// No description provided for @onboard3.
  ///
  /// In en, this message translates to:
  /// **'Those who are merciful will be shown mercy by the most merciful'**
  String get onboard3;

  /// No description provided for @playlistname.
  ///
  /// In en, this message translates to:
  /// **'Playlist Name'**
  String get playlistname;

  /// No description provided for @typename.
  ///
  /// In en, this message translates to:
  /// **'Type Name...'**
  String get typename;

  /// No description provided for @addlist.
  ///
  /// In en, this message translates to:
  /// **'Add List'**
  String get addlist;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @onboard1.
  ///
  /// In en, this message translates to:
  /// **'Whoever guides someone to goodness will have a similar reward!'**
  String get onboard1;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @artistsong.
  ///
  /// In en, this message translates to:
  /// **'Artist Songs'**
  String get artistsong;

  /// No description provided for @albumsong.
  ///
  /// In en, this message translates to:
  /// **'Album Songs'**
  String get albumsong;

  /// No description provided for @onboardingText1.
  ///
  /// In en, this message translates to:
  /// **'From the latest to the greatest hits, play your favourite tracks on Deenily now!'**
  String get onboardingText1;

  /// No description provided for @onboardingText2.
  ///
  /// In en, this message translates to:
  /// **'Discover trending hits and enjoy seamless music streaming on Deenily!'**
  String get onboardingText2;

  /// No description provided for @onboardingText3.
  ///
  /// In en, this message translates to:
  /// **'Your music journey starts here. Listen anytime, anywhere with Deenily!'**
  String get onboardingText3;

  /// No description provided for @chooselanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooselanguage;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone : '**
  String get phone;

  /// No description provided for @allartist.
  ///
  /// In en, this message translates to:
  /// **'All Artists'**
  String get allartist;

  /// No description provided for @searchartists.
  ///
  /// In en, this message translates to:
  /// **'Search artists..'**
  String get searchartists;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'LANGUAGE'**
  String get languages;

  /// No description provided for @addplaylist.
  ///
  /// In en, this message translates to:
  /// **'Add Playlist'**
  String get addplaylist;

  /// No description provided for @favsong.
  ///
  /// In en, this message translates to:
  /// **'Favortie Songs'**
  String get favsong;

  /// No description provided for @addsong.
  ///
  /// In en, this message translates to:
  /// **'Add Songs'**
  String get addsong;

  /// No description provided for @nonumber.
  ///
  /// In en, this message translates to:
  /// **'No Number'**
  String get nonumber;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @logoutconf.
  ///
  /// In en, this message translates to:
  /// **'Logout Conformation'**
  String get logoutconf;

  /// No description provided for @sure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out'**
  String get sure;

  /// No description provided for @yesi.
  ///
  /// In en, this message translates to:
  /// **'Yes, I agree'**
  String get yesi;

  /// No description provided for @deletac.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deletac;

  /// No description provided for @deletesure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account'**
  String get deletesure;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undo'**
  String get action;

  /// No description provided for @del.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get del;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
