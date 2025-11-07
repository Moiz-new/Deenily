import 'package:deenily/Core/Constant/main_button.dart';
import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/modules/auth/ui/onboarding.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../Core/Constant/app_color.dart';
import '../../../Core/utils/pretty_log.dart';
import '../../../provider/app_state_provider.daet.dart';
import '../../../services/api_services/LanguageService.dart';
import '../auth_service/goggle_signin_service.dart';
import '../auth_service/number_signin_service.dart';
import 'otp_screen.dart';
import 'package:deenily/l10n/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  final AuthService _authService = AuthService();
  final NumberAuth _numberAuth = NumberAuth();
  final LanguageService _languageService = LanguageService();
  final String language;

  final TextEditingController countryCodeController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  LoginScreen({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthStateProvider>(
      builder: (context, appState, child) {
        return Stack(
          children: [
            Scaffold(
              body: Stack(
                children: [
                  // Background image
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    child: Image.asset(
                      'assets/images/bg_login.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                  // Main content
                  SafeArea(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight:
                                MediaQuery.of(context).size.height -
                                MediaQuery.of(context).padding.top -
                                MediaQuery.of(context).padding.bottom,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const Spacer(),
                                // App Title
                                Text(
                                  AppLocalizations.of(context)!.deenily,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 35,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppLocalizations.of(context)!.reverttotrutth,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 30,
                                  ),
                                ),
                                const SizedBox(height: 40),

                                // Phone Number Input
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 80,
                                      child: TextField(
                                        controller: countryCodeController,
                                        keyboardType: TextInputType.phone,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: '+91',
                                          hintStyle: const TextStyle(
                                            color: Colors.white54,
                                          ),
                                          filled: true,
                                          fillColor: Colors.white.withOpacity(
                                            0.1,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 16,
                                              ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: const BorderSide(
                                              color: Colors.white,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: const BorderSide(
                                              color: Colors.white54,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: const BorderSide(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        maxLength: 10,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                          LengthLimitingTextInputFormatter(10),
                                        ],
                                        controller: phoneController,
                                        keyboardType: TextInputType.phone,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        decoration: InputDecoration(
                                          counterText: '',
                                          hintText:
                                              AppLocalizations.of(
                                                context,
                                              )!.number,
                                          hintStyle: const TextStyle(
                                            color: Colors.white54,
                                          ),
                                          filled: true,
                                          fillColor: Colors.white.withOpacity(
                                            0.1,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 16,
                                              ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: const BorderSide(
                                              color: Colors.white,
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: const BorderSide(
                                              color: Colors.white54,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            borderSide: const BorderSide(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // Continue Button
                                MainButton(
                                  text:
                                      AppLocalizations.of(
                                        context,
                                      )!.continueText,
                                  onPressed: () => _sendOtp(context),
                                ),
                                const SizedBox(height: 15),

                                // OR Divider
                                Text(
                                  AppLocalizations.of(context)!.or,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 15),

                                // Google Sign In Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed:
                                        () => _handleGoogleSignIn(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AppColor.button_background_color,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(35),
                                        side: BorderSide.none,
                                      ),
                                      elevation: 2,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          'assets/images/google_logo.png',
                                          width: 24,
                                          height: 24,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.googlecontinue,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 50),

                                // Terms and Conditions
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.bycontinue,
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        // TODO: Navigate to Terms and Conditions page
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.termandcondition,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Loading Overlay
            if (appState.loading)
              Container(
                color: Colors.black.withOpacity(0.6),
                child: const Center(child: ColorChangingLoader()),
              ),
          ],
        );
      },
    );
  }

  /// Handles Google Sign-In process with language update
  Future<void> _handleGoogleSignIn(BuildContext context) async {
    final appState = context.read<AuthStateProvider>();

    try {
      appState.setLoading(true);

      // Step 1: Sign in with Google
      final result = await _authService.signInWithGoogle();

      if (result == null) {
        appState.setLoading(false);
        _showAnimatedSnackBar(
          context,
          success: false,
          message: "Sign-In failed. Please try again.",
        );
        return;
      }

      if (result['success'] != true) {
        appState.setLoading(false);
        _showAnimatedSnackBar(
          context,
          success: false,
          message: result['message'] ?? "Sign-In failed",
        );
        return;
      }

      // Step 2: Extract token and user data
      final backendToken = result['token'] as String?;
      final userData = result['userData'] as Map<String, dynamic>?;

      if (backendToken == null || backendToken.isEmpty) {
        appState.setLoading(false);
        _showAnimatedSnackBar(
          context,
          success: false,
          message: "Failed to get authentication token",
        );
        return;
      }
      prettyLog(
        title: 'Google Sign-In Success ✅',
        emoji: '🟢',
        messages: [
          'Token: $backendToken',
          'User: ${userData?['email'] ?? 'Unknown'}',
        ],
      );
      // Step 3: Save token to app state
      appState.setJwtToken(backendToken);

      // Step 4: Update language
      final languageResponse = await _languageService.updateLanguage(
        language: language,
        token: backendToken,
      );

      appState.setLoading(false);

      if (languageResponse['success'] == true) {
        // Language updated successfully
        _showAnimatedSnackBar(
          context,
          success: true,
          message:
              languageResponse['message'] ?? 'Language updated successfully',
        );

        // Update app state with Google login
        await appState.loginWithGoogle();

        // Navigate to onboarding screen after a short delay
        await Future.delayed(const Duration(seconds: 1));

        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const Onboarding()),
            (Route<dynamic> route) => false,
          );
        }
      } else {
        // Language update failed, but Google sign-in succeeded
        _showAnimatedSnackBar(
          context,
          success: false,
          message: languageResponse['error'] ?? 'Failed to update language',
        );

        // Still update app state and navigate
        await appState.loginWithGoogle();

        await Future.delayed(const Duration(seconds: 2));

        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const Onboarding()),
            (Route<dynamic> route) => false,
          );
        }
      }
    } catch (e) {
      appState.setLoading(false);
      debugPrint('Error in _handleGoogleSignIn: $e');
      _showAnimatedSnackBar(
        context,
        success: false,
        message: "An unexpected error occurred",
      );
    }
  }

  /// Sends OTP to the provided phone number
  Future<void> _sendOtp(BuildContext context) async {
    final appState = context.read<AuthStateProvider>();
    final phone = phoneController.text.trim();

    if (phone.isEmpty) {
      _showAnimatedSnackBar(
        context,
        success: false,
        message: AppLocalizations.of(context)!.enternumber,
      );
      return;
    }

    if (phone.length < 10) {
      _showAnimatedSnackBar(
        context,
        success: false,
        message: AppLocalizations.of(context)!.fullnumber,
      );
      return;
    }

    final mobile = phone;

    try {
      appState.setLoading(true);
      final response = await _numberAuth.sendOtp(mobile);
      appState.setLoading(false);

      if (response['success'] == true) {
        _showAnimatedSnackBar(
          context,
          success: true,
          message: AppLocalizations.of(context)!.otpsend,
        );

        // Navigate to OTP verification screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpScreen(mobile: mobile, language: language),
          ),
        );
      } else {
        _showAnimatedSnackBar(
          context,
          success: false,
          message:
              "Error: ${response['error'] ?? AppLocalizations.of(context)!.somethingWentWrong}",
        );
      }
    } catch (e) {
      appState.setLoading(false);
      debugPrint('Error in _sendOtp: $e');
      _showAnimatedSnackBar(
        context,
        success: false,
        message: "Network error. Please try again.",
      );
    }
  }

  /// Shows an animated snackbar with success or error message
  void _showAnimatedSnackBar(
    BuildContext context, {
    required bool success,
    required String message,
  }) {
    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      content: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: success ? Colors.green.shade600 : Colors.red.shade600,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              success ? Icons.check_circle_rounded : Icons.error_rounded,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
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
