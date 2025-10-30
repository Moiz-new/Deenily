import 'dart:convert';
import 'package:deenily/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Core/Constant/app_color.dart';
import '../../Core/controller/language_change_controller.dart';
import '../../services/api_services/LanguageService.dart';

class SelectLanguage extends StatefulWidget {
  const SelectLanguage({super.key});

  @override
  State<SelectLanguage> createState() => _SelectLanguageState();
}

class _SelectLanguageState extends State<SelectLanguage> {
  final List<String> languages = ['English', 'Urdu', 'Arabic'];
  String? selectedLanguage = 'English';
  final LanguageService _languageService = LanguageService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final langCtrl = context.read<LanguageChangeController>();
    selectedLanguage = langCtrl.languageName;
  }

  Locale _mapLanguageToLocale(String lang) {
    switch (lang) {
      case 'Urdu':
        return const Locale('ur');
      case 'Arabic':
        return const Locale('ar');
      default:
        return const Locale('en');
    }
  }

  String _mapLanguageToApiFormat(String lang) {
    switch (lang) {
      case 'Urdu':
        return 'ur';
      case 'Arabic':
        return 'ar';
      default:
        return 'en';
    }
  }

  Future<void> _updateLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    setState(() {
      _isLoading = true;
    });

    // TODO: Replace this with your actual token retrieval method
    // You might get it from SharedPreferences, Provider, or another state management solution

    if (token == null || token.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication token not found'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    final result = await _languageService.updateLanguage(
      language: _mapLanguageToApiFormat(lang),
      token: token,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Language updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['error'] ?? 'Failed to update language'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final langCtrl = context.read<LanguageChangeController>();

    return Scaffold(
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
            child: Column(
              children: [
                AppBar(
                  leading: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  title: Text(
                    AppLocalizations.of(context)!.chooselanguage,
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
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColor.grey_button,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context)!.languages,
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),

                          ///radio button
                          ...languages.map((lang) {
                            return RadioListTile<String>(
                              value: lang,
                              groupValue: selectedLanguage,
                              onChanged:
                                  _isLoading
                                      ? null
                                      : (value) async {
                                        if (value == null) return;
                                        setState(() {
                                          selectedLanguage = value;
                                        });

                                        // Update local language
                                        await langCtrl.changeLanguage(
                                          _mapLanguageToLocale(value),
                                        );

                                        // Update language on server
                                        await _updateLanguage(value);
                                      },
                              title: Text(
                                lang,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              activeColor: Colors.orangeAccent,
                              controlAffinity: ListTileControlAffinity.trailing,
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.orangeAccent),
              ),
            ),
        ],
      ),
    );
  }
}
