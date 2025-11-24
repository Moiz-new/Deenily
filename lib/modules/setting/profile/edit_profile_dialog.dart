import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:deenily/Core/Constant/app_color.dart';
import 'package:deenily/modules/auth/auth_service/number_signin_service.dart';
import 'package:deenily/modules/setting/profile/animated_snackbar.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Core/utils/logger_utils.dart';
import '../../../l10n/app_localizations.dart';

class EditProfileDialog extends StatefulWidget {
  final String currentName;
  final String coverImage;

  const EditProfileDialog({
    super.key,
    required this.currentName,
    required this.coverImage,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  File? _pickedImage;
  late TextEditingController _nameController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                 Text(
                  AppLocalizations.of(context)!.editProfile,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),

                /// Avatar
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
                              // Only update using dialog state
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

                /// Name field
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

                /// Buttons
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
                      onPressed: _loading
                          ? null
                          : () async {
                        final newName = _nameController.text.trim();

                        if (newName.isNotEmpty || _pickedImage != null) {
                          // 1️⃣ Update profile first
                          await _updateProfile(newName, _pickedImage);

                          // 2️⃣ Then close the dialog
                          if (mounted) Navigator.pop(context);
                        }
                      },
                      child: Text(
                        AppLocalizations.of(context)!.update,
                        style: const TextStyle(color: Colors.white70),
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

  /// Avatar builder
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

    if (widget.coverImage.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: widget.coverImage,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          placeholder: (context, url) => const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
          errorWidget: (context, url, error) => Text(
            widget.currentName.isNotEmpty
                ? widget.currentName[0].toUpperCase()
                : "U",
            style: const TextStyle(fontSize: 30, color: Colors.white),
          ),
        ),
      );
    }

    return Text(
      widget.currentName.isNotEmpty
          ? widget.currentName[0].toUpperCase()
          : "U",
      style: const TextStyle(fontSize: 30, color: Colors.white),
    );
  }

  /// Image picker
  Future<File?> _pickImageFromDialog() async {
    File? pickedFile;

    await showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.add_playlist,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.white),
              title: const Text('Camera', style: TextStyle(color: Colors.white)),
              onTap: () async {
                final picker = ImagePicker();
                try {
                  final file = await picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 70,
                  );
                  if (file != null) pickedFile = File(file.path);
                } catch (e) {
                  LoggerUtil.error('Camera error: $e', tag: 'EditProfile');
                }
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo, color: Colors.white),
              title:
              const Text('Gallery', style: TextStyle(color: Colors.white)),
              onTap: () async {
                final picker = ImagePicker();
                try {
                  final file = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 70,
                  );
                  if (file != null) pickedFile = File(file.path);
                } catch (e) {
                  LoggerUtil.error('Gallery error: $e', tag: 'EditProfile');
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

  /// Profile update API
  Future<void> _updateProfile(String newName, File? newImage) async {
    if (!mounted) return;

    final token = context.read<AuthStateProvider>().jwtToken;
    if (token.isEmpty) {
      AnimatedSnackbar(success: false, message: 'Please login first');
      return;
    }

    setState(() => _loading = true);
    try {
      final result = await NumberAuth()
          .updateProfile(
        token: token,
        name: newName,
        coverImageFile: newImage,
      )
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;
      setState(() => _loading = false);

      if (result['success'] == true) {
        final updatedUser = result['user'];
        final prefs = await SharedPreferences.getInstance();

        if (updatedUser != null) {
          await prefs.setString(
            'user_name',
            updatedUser['name'] ?? newName,
          );
          await prefs.setString(
            'cover_image',
            updatedUser['coverImage'] ?? widget.coverImage,
          );
        }

        AnimatedSnackbar(
          success: true,
          message: 'Profile updated successfully!',
        );
      } else {
        AnimatedSnackbar(
          success: false,
          message: result['message'] ?? 'Failed to update profile.',
        );
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      LoggerUtil.error('Profile update error: $e', tag: 'EditProfile');
      AnimatedSnackbar(
        success: false,
        message: 'Error updating profile',
      );
    }
  }
}
