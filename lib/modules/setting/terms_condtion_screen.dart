import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../l10n/app_localizations.dart';

import '../../provider/terms_fqs_provider.dart';

class TermsCondtionScreen extends StatefulWidget {
  const TermsCondtionScreen({super.key});

  @override
  State<TermsCondtionScreen> createState() => _TermsCondtionScreenState();
}

class _TermsCondtionScreenState extends State<TermsCondtionScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch terms and conditions when screen opens
    Future.microtask(() {
      Provider.of<TermsConditionProvider>(context, listen: false)
          .getTermsCondition();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TermsConditionProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 16,
            color: Colors.white,
          ),
        ),
        title: Text(
          AppLocalizations.of(context)!.termandcondition,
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
        width: double.infinity,
        height: double.infinity,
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
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : provider.termsText == null
            ? const Center(
          child: Text(
            'Failed to load Terms & Conditions.',
            style: TextStyle(color: Colors.white70),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Text(
            textAlign: TextAlign.justify,
            provider.termsText!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.7,

            ),
          ),
        ),
      ),
    );
  }
}
