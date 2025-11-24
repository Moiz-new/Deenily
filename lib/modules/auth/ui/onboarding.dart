import 'package:deenily/Core/Constant/app_color.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int currentIndex = 0;

  List<Map<String, String>> get onBoardData => [
    {
      "image": "assets/images/on_boarding_three.png",
      "text":                        AppLocalizations.of(context)!.onboard1,

    },
    {
      "image": "assets/images/on_boarding_first.png",
      "text":    AppLocalizations.of(context)!.onboard2,
    },
    {
      "image": "assets/images/on_boarding_four.png",
      "text":
      AppLocalizations.of(context)!.onboard3,
    },
  ];

  void _nextPage() {
    setState(() {
      if (currentIndex < onBoardData.length - 1) {
        currentIndex++;
      } else {
        context.read<AuthStateProvider>().completeOnboarding();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
              (Route<dynamic> route) => false, // remove all previous routes
        );

      }
    } );
  }

  @override
  Widget build(BuildContext context) {
    MediaQuery.of(context).size.height;
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Background image
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Image.asset(onBoardData[currentIndex]['image']!,fit: BoxFit.fill,),
          ),
          // Gradient container with text + button
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              width: double.infinity,
              height: 250,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColor.onboarding_one,
                    AppColor.onboarding_two,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(40), // rounded top corners
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      onBoardData[currentIndex]["text"]!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      softWrap: true,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: _nextPage,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            color: AppColor.button_color,
                          ),
                          child: const Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
