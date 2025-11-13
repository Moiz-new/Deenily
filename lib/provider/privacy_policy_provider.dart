

import 'package:deenily/modules/setting/service/setting_api_service.dart';
import 'package:flutter/foundation.dart';

class PrivacyPolicyProvider extends ChangeNotifier {
  final SettingApiService _service = SettingApiService();


  // ===== Terms & Conditions =====
  bool _isLoading = false;
  String? _termsText;
  // bool isLoading = false;
  Map<String, dynamic>? policyData;

  bool get isLoading => _isLoading;
  String? get termsText => _termsText;
  Future<void> getPrivacyPolicy() async {
    _isLoading = true;
    notifyListeners();

    final data = await _service.fetchPrivacyPolicy();

    if (data != null) {
      policyData = data;
    }
    _isLoading = false;
    notifyListeners();
  }


}
