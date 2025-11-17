import 'package:cached_network_image/cached_network_image.dart';
import 'package:deenily/Core/Constant/app_color.dart';
import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/Core/utils/logger_utils.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:deenily/modules/auth/ui/otp_screen.dart';
import 'package:deenily/modules/setting/profile/animated_snackbar.dart';
import 'package:deenily/modules/setting/profile/edit_profile_dialog.dart';
import 'package:deenily/modules/setting/profile/google_auth_service.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/auth_service/number_signin_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = '';
  String phone = '';
  String email = '';
  String coverImage = '';
  bool loading = true;
  final String language = '';

  final TextEditingController _nameController = TextEditingController();

  bool get isEmailLinked => email.isNotEmpty;

  bool get isPhoneLinked => phone.isNotEmpty;

  Future<void> _checkLoginProvider() async {
    final firebase_auth.FirebaseAuth auth = firebase_auth.FirebaseAuth.instance;
    final user = auth.currentUser;

    if (user == null) return;

    // Detect provider login correctly
    if (user.providerData.isNotEmpty) {
      for (var provider in user.providerData) {
        debugPrint("🔍 Provider ID: ${provider.providerId}");

        if (provider.providerId == 'password' ||
            provider.providerId == 'google.com') {
          // Email login
          setState(() {
            if (user.email != null && user.email!.isNotEmpty) {
              email = user.email!;
            }
          });
        } else if (provider.providerId == 'phone') {
          // Phone login
          setState(() {
            if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
              phone = user.phoneNumber!;
            }
          });
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 2));
      if (mounted) {
        await _checkLoginProvider();
        await _fetchProfile();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bothLinked = isEmailLinked && isPhoneLinked;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
        ),
        title: Text(
          AppLocalizations.of(context)!.profile,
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
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColor.backgound_u, AppColor.backgound_l],
              ),
            ),
          ),
          loading
              ? const Center(child: ColorChangingLoader())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: AppColor.text_color,
                          child:
                              coverImage.isNotEmpty
                                  ? ClipOval(
                                    child: CachedNetworkImage(
                                      imageUrl: coverImage,
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      placeholder:
                                          (context, url) => const Center(
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2,
                                            ),
                                          ),
                                      errorWidget: (context, url, error) {
                                        return Text(
                                          name.isNotEmpty
                                              ? name[0].toUpperCase()
                                              : "U",
                                          style: const TextStyle(
                                            fontSize: 70,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                  : Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : "U",
                                    style: const TextStyle(
                                      fontSize: 70,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: GestureDetector(
                            onTap: () async {
                              await showDialog(
                                context: context,
                                builder:
                                    (_) => EditProfileDialog(
                                      currentName: name,
                                      coverImage: coverImage,
                                    ),
                              );

                              // 🔥 Refresh profile after update
                              await _fetchProfile();
                            },

                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.edit,
                                color: AppColor.backgound_u,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      name.isNotEmpty ? name : "User",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_android,
                          color: Colors.white70,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          phone.isNotEmpty ? phone : 'No number linked',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.email_outlined,
                          color: Colors.white70,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            email.isNotEmpty ? email : 'No email linked',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    if (!bothLinked)
                      Column(
                        children: [
                          if (!isPhoneLinked)
                            _buildGradientButton(
                              text: "Link Phone Number",
                              icon: Icons.phone_android,
                              colors: const [
                                Color(0xFF42A5F5),
                                Color(0xFF1976D2),
                              ],
                              onTap: _showPhoneInputDialog,
                            ),
                          if (!isPhoneLinked) const SizedBox(height: 20),
                          if (!isEmailLinked)
                            _buildGradientButton(
                              text: "Link Google Email",
                              icon: Icons.email_outlined,
                              colors: const [
                                Color(0xFF66BB6A),
                                Color(0xFF2E7D32),
                              ],
                              onTap: () async {
                                final token =
                                    context.read<AuthStateProvider>().jwtToken;

                                if (token.isEmpty) {
                                  AnimatedSnackbar(
                                    success: false,
                                    message: 'Please login first',
                                  );
                                  return;
                                }

                                final linkedEmail = await GoogleAuthService()
                                    .linkGoogleEmail(token);

                                if (linkedEmail != null && mounted) {
                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setString(
                                    'user_email',
                                    linkedEmail,
                                  );
                                  setState(() => email = linkedEmail);

                                  AnimatedSnackbar(
                                    success: true,
                                    message: 'Email linked successfully!',
                                  );
                                } else {
                                  AnimatedSnackbar(
                                    success: false,
                                    message: 'Failed to link Google email.',
                                  );
                                }
                              },
                            ),
                        ],
                      )
                    else
                      Container(),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  // 🔹 Custom reusable gradient button
  Widget _buildGradientButton({
    required String text,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Step 1: Phone input dialog
  void _showPhoneInputDialog() {
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Link your Phone"),
          content: TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: "Phone Number",
              hintText: "+91XXXXXXXXXX",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final enteredPhone = phoneController.text.trim();
                _sendOtp(context, enteredPhone);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Send OTP"),
            ),
          ],
        );
      },
    );
  }

  // 🔹 Send OTP Logic
  Future<void> _sendOtp(BuildContext context, String phone) async {
    final appState = context.read<AuthStateProvider>();
    final NumberAuth _numberAuth = NumberAuth();

    if (phone.isEmpty) return;
    if (phone.length < 10) return;

    try {
      appState.setLoading(true);
      final response = await _numberAuth.sendOtp(phone);
      appState.setLoading(false);

      if (response['success'] == true) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpScreen(mobile: phone, language: language),
          ),
        );
      } else {
        AnimatedSnackbar(success: false, message: "Failed to send OTP");
      }
    } catch (e) {
      appState.setLoading(false);
      LoggerUtil.error('Error sending OTP: $e', tag: 'ProfileScreen');
    }
  }

  // 🔹 Fetch profile data
  Future<void> _fetchProfile() async {
    try {
      final token = context.read<AuthStateProvider>().jwtToken;
      final prefs = await SharedPreferences.getInstance();

      final savedName = prefs.getString('user_name');
      final savedEmail = prefs.getString('user_email');
      final savedPhone = prefs.getString('mobile_number');
      final savedPhoto = prefs.getString('cover_image');

      // IMPORTANT FIX:
      // Do not overwrite email/phone if Firebase already detected them.
      setState(() {
        name = savedName ?? name;

        email = savedEmail?.isNotEmpty == true ? savedEmail! : email;
        phone = savedPhone?.isNotEmpty == true ? savedPhone! : phone;

        coverImage = savedPhoto ?? coverImage;
        loading = false;
      });

      if (token.isEmpty) return;

      final result = await NumberAuth()
          .getUserProfile(token: token)
          .timeout(const Duration(seconds: 10));

      if (result == null || result['success'] != true) return;

      final profileData = result['data'];
      if (profileData == null) return;

      // Save updated profile locally
      await prefs.setString('user_name', profileData['name'] ?? '');
      await prefs.setString('user_email', profileData['email'] ?? '');
      await prefs.setString('mobile_number', profileData['phone'] ?? '');
      await prefs.setString('cover_image', profileData['coverImage'] ?? '');

      // Do NOT overwrite email/phone with empty values
      setState(() {
        name = profileData['name'] ?? name;

        email =
            (profileData['email']?.isNotEmpty == true)
                ? profileData['email']
                : email;

        phone =
            (profileData['phone']?.isNotEmpty == true)
                ? profileData['phone']
                : phone;

        coverImage =
            profileData['coverImage']?.isNotEmpty == true
                ? profileData['coverImage']
                : coverImage;
      });
    } catch (e) {
      LoggerUtil.error('Profile fetch exception: $e', tag: 'ProfileScreen');
      if (mounted) setState(() => loading = false);
    }
  }
}
