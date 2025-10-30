class FaqModel {
  final bool success;
  final List<FaqItem> faqs;

  FaqModel({
    required this.success,
    required this.faqs,
  });

  factory FaqModel.fromJson(Map<String, dynamic> json) {
    return FaqModel(
      success: json['success'] ?? false,
      faqs: json['faqs'] != null
          ? List<FaqItem>.from(
        (json['faqs'] as List).map((x) => FaqItem.fromJson(x)),
      )
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'faqs': faqs.map((x) => x.toJson()).toList(),
  };
}

class FaqItem {
  final String question;
  final String answer;

  FaqItem({
    required this.question,
    required this.answer,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'question': question,
    'answer': answer,
  };
}
