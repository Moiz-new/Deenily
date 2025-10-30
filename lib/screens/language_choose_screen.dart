import 'package:deenily/Core/controller/language_change_controller.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import '../Core/Constant/app_color.dart';
import '../Core/Constant/custom_button.dart';
import '../modules/auth/ui/login_screen.dart';
import '../provider/app_state_provider.daet.dart'; // adjust path to your LoginScreen

class LanguageChooseScreen extends StatefulWidget {
  const LanguageChooseScreen({super.key});

  @override
  State<LanguageChooseScreen> createState() => _LanguageChooseScreenState();
}

class _LanguageChooseScreenState extends State<LanguageChooseScreen> {
  @override
  Widget build(BuildContext context) {
    // Only needed if you use LanguageChangeController for locale switching
    final langCtrl = context.read<LanguageChangeController>();

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColor.backgound_u,
                  AppColor.backgound_l,
                ],
              ),
            ),
          ),

          // Foreground content
          Padding(
            padding: const EdgeInsets.only(left: 15, right: 15, top: 60),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Choose Language',
                  style: TextStyle(
                    fontSize: 25,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                SvgPicture.asset(
                  'assets/images/icon_b.svg',
                  width: 140,
                  height: 140,
                ),
                const SizedBox(height: 40),
                const Text(
                  'Deenily',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 40,
                  ),
                ),
                const SizedBox(height: 35),

                // English
                CustomButton(
                  text: 'English',
                  onPressed: () => _onLanguageTap(const Locale('en')),
                ),
                const SizedBox(height: 10),

                // Urdu
                CustomButton(
                  text: 'اردو',
                  onPressed: () => _onLanguageTap(const Locale('ur')),
                ),
                const SizedBox(height: 10),

                // Arabic
                CustomButton(
                  text: 'عربی',
                  onPressed: () => _onLanguageTap(const Locale('ar')),
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Called when a language button is tapped.
  /// Called when a language button is tapped.
  Future<void> _onLanguageTap(Locale locale) async {
    final langCtrl = context.read<LanguageChangeController>();
    await langCtrl.changeLanguage(locale); // <-- actually change locale

    await context.read<AuthStateProvider>().selectLanguage();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LoginScreen(language: locale.languageCode),
      ),
    );
  }

}
