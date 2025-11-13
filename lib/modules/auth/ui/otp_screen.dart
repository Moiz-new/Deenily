import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_autofill/sms_autofill.dart';

import '../../../Core/Constant/app_color.dart';
import '../../../Core/Constant/main_button.dart';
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

class _OtpScreenState extends State<OtpScreen> with CodeAutoFill {
  final TextEditingController otpController = TextEditingController();
  final NumberAuth _numberAuth = NumberAuth();
  final LanguageService _languageService = LanguageService();

  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();

    debugPrint('📲 OTP SCREEN INITIATED');
    debugPrint('📞 User Mobile: ${widget.mobile}');
    debugPrint('🌐 Preferred Language: ${widget.language}');
    debugPrint('───────────────────────────────────────────────');

    // Track OTP field changes
    otpController.addListener(() {
      final len = otpController.text.trim().length;
      debugPrint('⌨️ OTP Changed: ${otpController.text}');
      setState(() => _isButtonEnabled = len == 4);
    });

    // Start listening for SMS autofill
    listenForCode();
    debugPrint('📡 Listening for incoming SMS via SmsAutoFill...');

    // Print app signature (for Android SMS Retriever)
    SmsAutoFill().getAppSignature.then((signature) {
      debugPrint('┌───────────────────────────────────┐');
      debugPrint('│ 📩 APP SIGNATURE for SMS Retriever│');
      debugPrint('│ Copy this to backend OTP message │');
      debugPrint('│ Format:                          │');
      debugPrint('│ <#> Your Deenily Tunes OTP is 1234│');
      debugPrint('│ $signature                        │');
      debugPrint('└───────────────────────────────────┘');
    });
  }

  @override
  void codeUpdated() {
    final received = code ?? '';
    debugPrint('📥 SMS CODE DETECTED: "$received"');
    if (received.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        otpController.text = received.trim();
        debugPrint('✅ OTP Auto-filled: ${otpController.text}');
        if (received.trim().length == 4 &&
            !context.read<AuthStateProvider>().loading) {
          debugPrint('⚡ Auto-verifying OTP...');
          _verifyOtp(context);
        }
      });
    }
  }

  @override
  void dispose() {
    debugPrint('🧹 Disposing OTP Screen...');
    cancel(); // Stop listening for SMS
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseDecoration = BoxDecoration(
      color: Colors.white.withAlpha(1),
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
      decoration: defaultPinTheme.decoration?.copyWith(color: Colors.white24),
    );

    final isLoading = context.watch<AuthStateProvider>().loading;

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

                /// OTP Input
                Pinput(
                  controller: otpController,
                  length: 4,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  defaultPinTheme: defaultPinTheme,
                  focusedPinTheme: focusedPinTheme,
                  submittedPinTheme: submittedPinTheme,
                  showCursor: true,
                  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                  onChanged:
                      (value) => debugPrint('⌨️ OTP input changed: "$value"'),
                  onCompleted: (pin) {
                    debugPrint('✅ User entered full OTP: "$pin"');
                    if (pin.trim().length == 4 && !isLoading) {
                      _verifyOtp(context);
                    }
                  },
                ),
                const SizedBox(height: 40),

                /// Verify Button
                MainButton(
                  text: AppLocalizations.of(context)!.verifyotp,
                  onPressed:
                      (_isButtonEnabled && !isLoading)
                          ? () {
                            debugPrint('🚀 VERIFY button pressed manually.');
                            _verifyOtp(context);
                          }
                          : null,
                ),
              ],
            ),
          ),

          // Loader overlay
          if (isLoading)
            Container(
              color: Colors.black.withAlpha(5),
              child: const Center(child: ColorChangingLoader()),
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

    debugPrint('🔐 Starting OTP verification...');
    debugPrint('📱 Mobile: $mobile');
    debugPrint('🔢 OTP: $otp');
    debugPrint('───────────────────────────────────────────────');

    if (otp.isEmpty) {
      debugPrint('⚠️ OTP field empty.');
      _showAnimatedSnackBar(
        context,
        false,
        AppLocalizations.of(context)!.pleaseenterotp,
      );
      return;
    }

    if (otp.length < 4) {
      debugPrint('⚠️ OTP less than 4 digits.');
      _showAnimatedSnackBar(
        context,
        false,
        AppLocalizations.of(context)!.otpmust4digit,
      );
      return;
    }

    appState.setLoading(true);
    try {
      final response = await _numberAuth.verifyOtp(mobile: mobile, otp: otp);
      debugPrint('📤 API verifyOtp() response: $response');

      if (response['success'] == true) {
        final token = response['token'] as String?;
        if (token != null && token.isNotEmpty) {
          debugPrint('🔑 Token received: $token');
          appState.setJwtToken(token);

          final data = response['user'] as Map<String, dynamic>?;
          if (data != null) {
            final userid = data['user']?['id'] as String? ?? mobile;
            debugPrint('👤 User ID: $userid');
            appState.setUserId(userid);

            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('mobile_number', mobile);

            await appState.completePhoneOtp();
            debugPrint('🌍 Updating user language...');
            final languageResponse = await _languageService.updateLanguage(
              language: widget.language,
              token: token,
            );
            debugPrint('📩 Language update response: $languageResponse');

            appState.setLoading(false);
            await Future.delayed(const Duration(milliseconds: 500));

            if (mounted) {
              debugPrint(
                '✅ OTP verified successfully. Navigating → Onboarding',
              );
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const Onboarding()),
                (route) => false,
              );
            }
          } else {
            debugPrint('❌ User data missing in response.');
            appState.setLoading(false);
            _showAnimatedSnackBar(
              context,
              false,
              AppLocalizations.of( context)!.somethingWentWrong,
            );
          }
        } else {
          debugPrint('❌ Token missing from API response.');
          appState.setLoading(false);
          _showAnimatedSnackBar(context, false, 'Token not received');
        }
      } else {
        debugPrint('❌ OTP verification failed: ${response['error']}');
        appState.setLoading(false);
        _showAnimatedSnackBar(
          context,
          false,
          "${AppLocalizations.of(context)!.otpverff}: ${response['error'] ?? AppLocalizations.of(context)!.somethingWentWrong}",
        );
      }
    } catch (e) {
      debugPrint('💥 Exception during OTP verification: $e');
      appState.setLoading(false);
      _showAnimatedSnackBar(context, false, "Error: $e");
    }
  }

  /// Custom dark-themed animated snackbar
  void _showAnimatedSnackBar(
    BuildContext context,
    bool success,
    String message,
  ) {
    debugPrint(
      success ? '✅ SnackBar success: $message' : '❌ SnackBar error: $message',
    );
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
              color: Colors.black.withAlpha(7),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              success ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
