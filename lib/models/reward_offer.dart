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
}
