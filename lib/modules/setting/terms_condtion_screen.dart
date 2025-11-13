import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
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
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
        ),
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColor.backgound_u, AppColor.backgound_l],
          ),
        ),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : provider.termsData == null
            ? const Center(
          child: Text(
            'Failed to load Terms & Conditions.',
            style: TextStyle(color: Colors.white70),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                provider.termsData!['title'] ?? '',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const Divider(color: Colors.white54, height: 24),

              // Display sections dynamically
              ...List.generate(
                (provider.termsData!['sections'] as List).length,
                    (index) {
                  final section = provider.termsData!['sections'][index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${section['id']}. ${section['title']}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (section['content'] is String)
                          Text(
                            section['content'],
                            textAlign: TextAlign.justify,
                            style: const TextStyle(
                              color: Colors.white70,
                              height: 1.6,
                            ),
                          )
                        else if (section['content'] is List)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: (section['content'] as List)
                                .map<Widget>(
                                  (item) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("• ",
                                        style: TextStyle(color: Colors.white70)),
                                    Expanded(
                                      child: Text(
                                        item.toString(),
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                                .toList(),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
