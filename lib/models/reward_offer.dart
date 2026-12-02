class RewardOffer {
  const RewardOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsCost,
    required this.benefitText,
    required this.category,
    this.bonusDataMb = 0.0,
    this.bonusMinutes = 0,
  });

  final String id;
  final String title;
  final String description;
  final int pointsCost;
  final String benefitText;
  final String category;
  final double bonusDataMb;
  final int bonusMinutes;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'pointsCost': pointsCost,
      'benefitText': benefitText,
      'category': category,
      'bonusDataMb': bonusDataMb,
      'bonusMinutes': bonusMinutes,
    };
  }

  factory RewardOffer.fromMap(Map<String, dynamic> map) {
    return RewardOffer(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      pointsCost: (map['pointsCost'] as num?)?.toInt() ?? 0,
      benefitText: map['benefitText'] as String? ?? '',
      category: map['category'] as String? ?? '',
      bonusDataMb: (map['bonusDataMb'] as num?)?.toDouble() ?? 0.0,
      bonusMinutes: (map['bonusMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}
