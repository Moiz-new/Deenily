import 'dart:async';
import 'package:deenily/Core/Constant/app_color.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../firebase_options.dart';
import '../provider/app_state_provider.daet.dart';
import 'language_choose_screen.dart';

class SplashOne extends StatefulWidget {
  const SplashOne({super.key});

  @override
  State<SplashOne> createState() => _SplashOneState();
}

class _SplashOneState extends State<SplashOne> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      // Navigator.push(context, MaterialPageRoute(builder: (context) => LanguageChooseScreen(),));
      context.read<AuthStateProvider>().finishSplash();
    });
  }

  Future<void> _initApp() async {
    try {
      // request permissions AFTER splash UI is visible
      final statuses =
          await [
            Permission.storage,
            Permission.manageExternalStorage,
            // if Permission.audio isn't recognized in your version, use Permission.microphone
            Permission.microphone,
          ].request();

      // optional: check statuses and handle denied/permanentlyDenied cases
      // e.g. if (statuses[Permission.storage]?.isDenied ?? true) { ... }

      // short optional delay to improve UX
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      debugPrint('Splash init error: $e');
    } finally {
      if (mounted) context.read<AuthStateProvider>().finishSplash();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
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

                  // Color(0xFF453772),
                  // Color(0xFF0E0E0E),
                ],
              ),
            ),
          ),

          /// Foreground content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/images/icon_b.svg',
                  width: 170,
                  height: 170,
                ),
                const SizedBox(height: 40),
                const Text(
                  'Deenily',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 50,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
