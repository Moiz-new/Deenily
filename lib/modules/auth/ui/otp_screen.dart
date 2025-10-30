import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../Core/Constant/app_color.dart';
import '../../../Core/Constant/main_button.dart';
import '../../../provider/app_state_provider.daet.dart';
import '../../../services/api_services/LanguageService.dart';
import '../auth_service/number_signin_service.dart';
import 'onboarding.dart';
import 'package:deenily/l10n/app_localizations.dart';

class OtpScreen extends StatefulWidget {
  final String mobile;
  final String language;
  const OtpScreen({super.key, required this.mobile, required this.language});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController otpController = TextEditingController();
  final NumberAuth _numberAuth = NumberAuth();
  final LanguageService _languageService = LanguageService();

  @override
  Widget build(BuildContext context) {
    final baseDecoration = BoxDecoration(
      color: Colors.white.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white38),
    );

    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 20,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      decoration: baseDecoration,
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: AppColor.Yellow),
      borderRadius: BorderRadius.circular(8),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: Colors.white24,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox.shrink(),
        title: Text(
          AppLocalizations.of(context)!.otpverification,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background gradient
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColor.backgound_u, AppColor.backgound_l],
              ),
            ),
          ),

          // Main content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppLocalizations.of(context)!.enterotp,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 25,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  AppLocalizations.of(context)!.codesent,
                  style: const TextStyle(color: Colors.white70, fontSize: 18),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.mobile,
                  style: const TextStyle(color: Colors.grey, fontSize: 18),
                ),
                const SizedBox(height: 20),
                Pinput(
                  controller: otpController,
                  length: 4,
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  submittedPinTheme: submittedPinTheme,
                  showCursor: true,
                  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                  onCompleted: (pin) {},
                ),
                const SizedBox(height: 40),
                MainButton(
                  text: AppLocalizations.of(context)!.verifyotp,
                  onPressed: () => _verifyOtp(context),
                ),
              ],
            ),
          ),

          // Loader overlay
          if (context.watch<AuthStateProvider>().loading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: ColorChangingLoader(),
              ),
            ),
        ],
      ),
    );
  }

  /// Verify OTP and update language
  Future<void> _verifyOtp(BuildContext context) async {
    final otp = otpController.text.trim();
    final mobile = widget.mobile;
    final appState = context.read<AuthStateProvider>();

    if (otp.isEmpty) {
      _showAnimatedSnackBar(context, false, AppLocalizations.of(context)!.pleaseenterotp);
      return;
    }

    if (otp.length < 4) {
      _showAnimatedSnackBar(context, false, AppLocalizations.of(context)!.otpmust4digit);
      return;
    }

    appState.setLoading(true);
    try {
      // Step 1: Verify OTP
      final response = await _numberAuth.verifyOtp(mobile: mobile, otp: otp);

      if (response['success'] == true) {
        final token = response['token'] as String?;
        if (token != null && token.isNotEmpty) {
          appState.setJwtToken(token);

          final data = response['user'] as Map<String, dynamic>?;
          if (data != null) {
            final userid = data['user']?['id'] as String? ?? mobile;
            appState.setUserId(userid);

            // Save mobile number to shared preferences
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('mobile_number', mobile);

            await appState.completePhoneOtp();

            // Step 2: Update language using the token
            final languageResponse = await _languageService.updateLanguage(
              language: widget.language,
              token: token,
            );

            appState.setLoading(false);

            if (languageResponse['success'] == true) {
              // Language updated successfully, navigate to next screen
            /*  _showAnimatedSnackBar(
                context,
                true,
                languageResponse['message'] ?? 'Language updated successfully',
              );*/

              // Optional: Update user data in provider if needed
              final userData = languageResponse['user'] as Map<String, dynamic>?;
              if (userData != null) {
                // You can store user data in provider here if needed
                // appState.setUserData(userData);
              }

              // Navigate after a short delay to show success message
              await Future.delayed(const Duration(seconds: 1));

              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Onboarding()),
                      (route) => false,
                );
              }
            } else {
              // Language update failed, but OTP was verified
             /* _showAnimatedSnackBar(
                context,
                false,
                languageResponse['error'] ?? 'Failed to update language',
              );*/

              // Still navigate forward since OTP was verified
              await Future.delayed(const Duration(seconds: 2));

              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Onboarding()),
                      (route) => false,
                );
              }
            }
          } else {
            appState.setLoading(false);
            _showAnimatedSnackBar(context, false, AppLocalizations.of(context)!.somethingWentWrong);
          }
        } else {
          appState.setLoading(false);
          _showAnimatedSnackBar(context, false, 'Token not received');
        }
      } else {
        appState.setLoading(false);
        _showAnimatedSnackBar(
          context,
          false,
          "${AppLocalizations.of(context)!.otpverff}: ${response['error'] ?? AppLocalizations.of(context)!.somethingWentWrong}",
        );
      }
    } catch (e) {
      appState.setLoading(false);
      _showAnimatedSnackBar(context, false, "Error: $e");
    }
  }
  /// Custom dark-themed animated snackbar
  void _showAnimatedSnackBar(BuildContext context, bool success, String message) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: const Duration(seconds: 3),
      content: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: success ? Colors.green.shade600 : Colors.red.shade600,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.7),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(success ? Icons.check_circle : Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }}