import 'package:deenily/models/faqmodel.dart';
import 'package:deenily/modules/setting/service/setting_api_service.dart';
import 'package:flutter/material.dart';

class TermsConditionProvider extends ChangeNotifier {
  final SettingApiService _service = SettingApiService();


  // ===== Terms & Conditions =====
  bool _isLoading = false;
  String? _termsText;

  bool get isLoading => _isLoading;
  String? get termsText => _termsText;
  Map<String, dynamic>? termsData;

  Future<void> getTermsCondition() async {
    _isLoading = true;
    notifyListeners();

    final data = await _service.fetchTermsCondition();

    if (data != null) {
      termsData = data;
    }
    _isLoading = false;
    notifyListeners();
  }


  //FAQs

bool _isFaqLoading =false;
  FaqModel? _faqData;
  String?_faqError;
  bool get isFaqLoading=>_isFaqLoading;
  FaqModel? get faqData => _faqData;
  String? get faqError => _faqError;

  Future<void> fetchFaqs() async {
    _isFaqLoading = true;
    _faqError = null;
    notifyListeners();

    try{
      final data = await _service.fetchFaqs();
      if (data != null) {
        _faqData = data;
      }
      else{
        _faqError = 'Failed to fetch FAQs';
      }
    }catch (e){
      _faqError = 'Error fetching FAQs: $e';
    }
    _isFaqLoading = false;
    notifyListeners();
    }

}
