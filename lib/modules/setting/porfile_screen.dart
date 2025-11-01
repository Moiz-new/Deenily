import 'dart:io';
import 'package:deenily/Core/utils/colorloader.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../Core/Constant/app_color.dart';
import '../../Core/utils/logger_utils.dart';
import '../../provider/app_state_provider.daet.dart';
import '../auth/auth_service/number_signin_service.dart';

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
  File? _pickedImage;

  final TextEditingController _nameController = TextEditingController();

  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _fetchProfile();
        }
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firebase_auth.User? user = _auth.currentUser;
    final isPhoneLogin =
        context.watch<AuthStateProvider>().authMethod == AuthMethod.phone;

    final displayEmail = isPhoneLogin ? '' : user?.email ?? email;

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
                            onTap:
                                () => showDialog(
                                  context: context,
                                  builder: (_) => _showEditNameDialog(),
                                ),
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
                    if (!isPhoneLogin)
                      Row(
                        children: [
                          Text(
                            AppLocalizations.of(context)!.email,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              displayEmail,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.phone,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          phone.isNotEmpty
                              ? phone
                              : AppLocalizations.of(context)!.nonumber,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    /*const SizedBox(height: 40),
                // LOGOUT BUTTON
                ElevatedButton.icon(
                  onPressed: () => _showLogoutDialog(),
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),*/
                  ],
                ),
              ),
        ],
      ),
    );
  }

  // LOGOUT CONFIRMATION DIALOG
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColor.add_playlist,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Logout',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: const Text(
              'Are you sure you want to logout?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context); // Close dialog
                  await _handleLogout();
                },
                child: const Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  // HANDLE LOGOUT - Fixed to use AuthStateProvider.logout()
  Future<void> _handleLogout() async {
    try {
      setState(() => loading = true);

      // Call the logout method from AuthStateProvider
      // This will handle stopping the player and clearing all data
      final authState = context.read<AuthStateProvider>();
      await authState.logout(context);

      if (mounted) {
        setState(() => loading = false);

        // Navigate to language selection screen (first screen)
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/', // Root route - replace with your actual first screen route
          (route) => false,
        );

        _showAnimatedSnackBar(
          context,
          success: true,
          message: 'Logged out successfully',
        );
      }
    } catch (e) {
      LoggerUtil.error('Logout error: $e', tag: 'ProfileScreen');
      if (mounted) {
        setState(() => loading = false);
        _showAnimatedSnackBar(
          context,
          success: false,
          message: 'Failed to logout. Please try again.',
        );
      }
    }
  }

  Future<void> _fetchProfile() async {
    if (!mounted) return;

    try {
      final token = context.read<AuthStateProvider>().jwtToken;

      print('Tokennnnnnnnnnnn$token');

      final prefs = await SharedPreferences.getInstance();
      final savedMobile = prefs.getString('mobile_number');
      final savedName = prefs.getString('user_name');
      final savedEmail = prefs.getString('user_email');
      final savedCoverImage = prefs.getString('cover_image');

      if (savedMobile != null || savedName != null) {
        if (mounted) {
          setState(() {
            phone = savedMobile ?? '';
            name = savedName ?? '';
            email = savedEmail ?? '';
            coverImage = savedCoverImage ?? '';
            loading = false;
          });
        }
      }

      if (token.isEmpty) {
        if (mounted && loading) {
          setState(() => loading = false);
        }
        return;
      }

      final result = await NumberAuth()
          .getUserProfile(token: token)
          .timeout(const Duration(seconds: 10));

      if (!mounted) return;

      if (result == null) {
        if (loading) {
          setState(() => loading = false);
        }
        LoggerUtil.error(
          'Profile fetch error: Result is null',
          tag: 'ProfileScreen',
        );
        return;
      }

      if (result['success'] == true) {
        final profileData = result['data'];

        if (profileData == null) {
          if (loading) {
            setState(() => loading = false);
          }
          LoggerUtil.error(
            'Profile fetch error: Profile data is null',
            tag: 'ProfileScreen',
          );
          return;
        }

        final newName = profileData['name']?.toString() ?? savedName ?? "User";
        final newPhone = profileData['phone']?.toString() ?? savedMobile ?? "";
        final newEmail = profileData['email']?.toString() ?? savedEmail ?? "";
        final newCoverImage =
            profileData['coverImage']?.toString() ?? savedCoverImage ?? "";

        await prefs.setString('user_name', newName);
        await prefs.setString('cover_image', newCoverImage);

        if (newPhone.isNotEmpty) {
          await prefs.setString('mobile_number', newPhone);
        }

        if (newEmail.isNotEmpty) {
          await prefs.setString('user_email', newEmail);
        }

        if (mounted) {
          setState(() {
            name = newName;
            phone = newPhone;
            email = newEmail;
            coverImage = newCoverImage;
            loading = false;
          });
        }
      } else {
        if (mounted && loading) {
          setState(() => loading = false);
        }
        LoggerUtil.error(
          'Profile fetch error: ${result['error'] ?? result['message'] ?? 'Unknown error'}',
          tag: 'ProfileScreen',
        );
      }
    } catch (e) {
      if (mounted && loading) {
        setState(() => loading = false);
      }
      LoggerUtil.error('Profile fetch exception: $e', tag: 'ProfileScreen');
    }
  }

  Future<void> _updateProfile(String newName, File? newImage) async {
    if (!mounted) return;

    final token = context.read<AuthStateProvider>().jwtToken;
    if (token.isEmpty) {
      _showAnimatedSnackBar(
        context,
        success: false,
        message: 'Please login first',
      );
      return;
    }

    setState(() => loading = true);

    try {
      final result = await NumberAuth()
          .updateProfile(token: token, name: newName, coverImageFile: newImage)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception('Update timeout');
            },
          );

      if (!mounted) return;

      setState(() => loading = false);

      if (result != null && result['success'] == true) {
        final updatedUser = result['user'];
        if (updatedUser != null) {
          final newNameValue = updatedUser['name'] ?? name;
          final newCoverImage = updatedUser['coverImage'] ?? coverImage;

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_name', newNameValue);
          await prefs.setString('cover_image', newCoverImage);

          if (mounted) {
            setState(() {
              name = newNameValue;
              coverImage = newCoverImage;
              _pickedImage = null;
            });
          }
          _showAnimatedSnackBar(
            context,
            success: true,
            message: 'Profile updated successfully',
          );
        } else {
          _showAnimatedSnackBar(
            context,
            success: false,
            message: 'Failed to update profile',
          );
        }
      } else {
        _showAnimatedSnackBar(
          context,
          success: false,
          message: result?['message'] ?? 'Failed to update profile',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
      }
      LoggerUtil.error('Profile update exception: $e', tag: 'ProfileScreen');
      _showAnimatedSnackBar(
        context,
        success: false,
        message:
            e.toString().contains('timeout')
                ? 'Update timeout. Please try again.'
                : 'Error updating profile',
      );
    }
  }

  Widget _showEditNameDialog() {
    _nameController.text = name;

    return StatefulBuilder(
      builder: (context, setStateDialog) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: AppColor.add_playlist,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Edit Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey,
                        child: _buildDialogAvatar(),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () async {
                            final picked = await _pickImageFromDialog();
                            if (picked != null) {
                              setStateDialog(() => _pickedImage = picked);
                            }
                          },
                          child: const CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.person, color: Colors.white),
                    hintText: 'Enter your name',
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: AppColor.grey_button,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        AppLocalizations.of(context)!.cancel,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () async {
                        final newName = _nameController.text.trim();
                        if (newName.isNotEmpty || _pickedImage != null) {
                          Navigator.pop(context);
                          await _updateProfile(newName, _pickedImage);
                        }
                      },
                      child: const Text(
                        'Update',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDialogAvatar() {
    if (_pickedImage != null) {
      return ClipOval(
        child: Image.file(
          _pickedImage!,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
        ),
      );
    }

    if (coverImage.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: coverImage,
          width: 80,
          height: 80,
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
              name.isNotEmpty ? name[0].toUpperCase() : "U",
              style: const TextStyle(fontSize: 30, color: Colors.white),
            );
          },
        ),
      );
    }

    return Text(
      name.isNotEmpty ? name[0].toUpperCase() : "U",
      style: const TextStyle(fontSize: 30, color: Colors.white),
    );
  }

  Future<File?> _pickImageFromDialog() async {
    File? pickedFile;
    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.add_playlist,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt, color: Colors.white),
                  title: const Text(
                    'Camera',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () async {
                    final picker = ImagePicker();
                    try {
                      final file = await picker
                          .pickImage(
                            source: ImageSource.camera,
                            imageQuality: 70,
                          )
                          .timeout(const Duration(seconds: 30));

                      if (file != null) {
                        pickedFile = File(file.path);
                      }
                    } catch (e) {
                      LoggerUtil.error(
                        'Camera error: $e',
                        tag: 'ProfileScreen',
                      );
                    }
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo, color: Colors.white),
                  title: const Text(
                    'Gallery',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () async {
                    final picker = ImagePicker();
                    try {
                      final file = await picker
                          .pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 70,
                          )
                          .timeout(const Duration(seconds: 30));

                      if (file != null) {
                        pickedFile = File(file.path);
                      }
                    } catch (e) {
                      LoggerUtil.error(
                        'Gallery error: $e',
                        tag: 'ProfileScreen',
                      );
                    }
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
    );
    return pickedFile;
  }

  void _showAnimatedSnackBar(
    BuildContext context, {
    required bool success,
    required String message,
  }) {
    if (!mounted) return;

    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      duration: const Duration(seconds: 2),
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
