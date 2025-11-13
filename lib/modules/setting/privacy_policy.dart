import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Core/Constant/app_color.dart';
import '../../provider/privacy_policy_provider.dart';

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<PrivacyPolicyProvider>(context, listen: false)
          .getPrivacyPolicy();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PrivacyPolicyProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.white),
        ),
        title: const Text(
          "Privacy Policy",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: AppColor.backgound_u,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColor.backgound_u, AppColor.backgound_l],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : provider.policyData == null
            ? const Center(
            child: Text('Failed to load Privacy Policy.',
                style: TextStyle(color: Colors.white70)))
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                provider.policyData!['title'] ?? '',
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const Divider(color: Colors.white54, height: 24),

              // Iterate over sections
              ...List.generate(
                (provider.policyData!['sections'] as List).length,
                    (index) {
                  final section =
                  provider.policyData!['sections'][index];
                  return Padding(
                    padding:
                    const EdgeInsets.symmetric(vertical: 10.0),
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
                                color: Colors.white70, height: 1.6),
                          )
                        else if (section['content'] is List)
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: (section['content'] as List)
                                .map<Widget>(
                                  (item) => Padding(
                                padding:
                                const EdgeInsets.symmetric(
                                    vertical: 2),
                                child: Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "• ",
                                      style: TextStyle(
                                          color: Colors.white70),
                                    ),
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
