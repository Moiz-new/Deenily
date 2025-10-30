import 'package:deenily/Core/Constant/main_button.dart';
import 'package:deenily/modules/setting/faqs_screen.dart';
import 'package:deenily/modules/setting/porfile_screen.dart';
import 'package:deenily/modules/setting/select_language.dart';
import 'package:deenily/modules/setting/terms_condtion_screen.dart';
import 'package:deenily/provider/AuthStateProvider.dart';
import 'package:deenily/provider/PlayerStateProvider.dart';
import 'package:deenily/screens/ads_screen.dart';
import 'package:deenily/screens/language_choose_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../provider/app_state_provider.daet.dart';
import '../auth/ui/login_screen.dart';
import 'helpcenter_screen.dart';
import 'package:deenily/l10n/app_localizations.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  Widget build(BuildContext context) {
    final User? user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        leading: const SizedBox.shrink(),
        title: Text(
          AppLocalizations.of(context)!.settings,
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
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColor.backgound_u,
              AppColor.backgound_l,
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 25),
                Container(
                  decoration: BoxDecoration(
                    color: AppColor.grey_button,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Column(
                      children: [
                        _buildSwitchRow(
                          title: AppLocalizations.of(context)!.miniplayer,
                          value: context.watch<PlayerStateProvider>().showMiniPlayer,
                          onChanged: (v) => context.read<PlayerStateProvider>().setMiniPlayerVisibility(v),
                        ),
                        _buildInfoRow(
                          icon: Icons.person,
                          title: AppLocalizations.of(context)!.profile,
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (context) => ProfileScreen()));
                          },
                        ),
                        _buildInfoRow(
                          icon: Icons.language,
                          title: AppLocalizations.of(context)!.language,
                          onTap: () async{
                           /* Navigator.push(context,
                                MaterialPageRoute(builder: (context) => SelectLanguage()));*/
                            await _signOut(context);
                            Navigator.pop(context);
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => LanguageChooseScreen()),
                                  (route) => false,
                            );
                          },
                        ),
                        _buildInfoRow(
                          icon: Icons.article,
                          title: AppLocalizations.of(context)!.terms,
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (context) => TermsCondtionScreen()));
                          },
                        ),
                        _buildInfoRow(
                          icon: Icons.info_outline,
                          title: AppLocalizations.of(context)!.faqs,
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (context) => FaqsScreen()));
                          },
                        ),
                        _buildInfoRow(
                          icon: Icons.delete,
                          title: AppLocalizations.of(context)!.deleteaccount,
                          onTap: () {
                            _showDeleteAccountDialog(context);
                          },
                        ),
                        _buildInfoRow(
                          icon: Icons.ads_click,
                          title: 'Ads Screen',
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (context) => AdScreen()));
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                MainButton(
                  text: AppLocalizations.of(context)!.logout,
                  onPressed: () {
                    _showLogoutConfirmationDialog(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, color: Colors.white)),
        Switch(value: value, onChanged: onChanged, activeColor: AppColor.Yellow),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return ListTile(
      trailing: Icon(icon, color: Colors.white),
      title: Text(title, style: const TextStyle(fontSize: 16, color: Colors.white)),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _signOut(BuildContext context) async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      context.read<AuthStateProvider>().logout(context);
      Navigator.push(context, MaterialPageRoute(builder: (context) => LanguageChooseScreen()));
    } catch (e) {
      print("Logout error: $e");
    }
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    bool isChecked = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: AppColor.button_color,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.white),
                borderRadius: BorderRadius.circular(15),
              ),
              title: Center(
                child: Text(
                  AppLocalizations.of(context)!.logoutconf,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppLocalizations.of(context)!.sure,
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    value: isChecked,
                    onChanged: (val) {
                      setStateDialog(() {
                        isChecked = val ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(AppLocalizations.of(context)!.yesi,
                        style: const TextStyle(color: Colors.white)),
                    activeColor: Colors.red,
                    checkColor: Colors.white,
                    side: const BorderSide(color: Colors.white, width: 2),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: isChecked
                      ? () async {
                    await _signOut(context);
                    Navigator.pop(context);
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => LanguageChooseScreen()),
                          (route) => false,
                    );
                  }
                      : null,
                  child: Text(
                    AppLocalizations.of(context)!.continueText,
                    style: TextStyle(
                      color: isChecked ? Colors.red : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    bool isChecked = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            backgroundColor: AppColor.button_color,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.white),
              borderRadius: BorderRadius.circular(15),
            ),
            title: Center(
              child: Text(
                AppLocalizations.of(context)!.deletac,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AppLocalizations.of(context)!.deletesure,
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 10),
                CheckboxListTile(
                  value: isChecked,
                  onChanged: (val) {
                    setStateDialog(() {
                      isChecked = val ?? false;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(AppLocalizations.of(context)!.yesi,
                      style: const TextStyle(color: Colors.white)),
                  activeColor: Colors.red,
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 2),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
              ),
              TextButton(
                onPressed: isChecked
                    ? () async {
                  Navigator.pop(context);
                  final provider = context.read<AuthStateProvider>();
                  final success = await provider.deleteAccount(context);
                  _showAnimatedSnackBar(context,
                      success: success,
                      message: success
                          ? "Account deleted successfully"
                          : "Failed to delete account");

                  if (success) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => LanguageChooseScreen()),
                          (route) => false,
                    );
                  }
                }
                    : null,
                child: Text(
                  AppLocalizations.of(context)!.del,
                  style: TextStyle(
                      color: isChecked ? Colors.red : Colors.grey,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        });
      },
    );
  }

  void _showAnimatedSnackBar(BuildContext context,
      {required bool success, required String message}) {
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
  }
}
