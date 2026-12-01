enum PackCategory {
  internet,
  minute,
  bundle,
  specialOffer,
}

class PackItem {
  const PackItem({
    required this.id,
    required this.title,
    required this.volumeText,
    required this.validityText,
    required this.priceBdt,
    this.originalPriceBdt,
    required this.category,
    this.tagText,
    this.gpPointsEarned = 10,
  });

  final String id;
  final String title;
  final String volumeText;
  final String validityText;
  final double priceBdt;
  final double? originalPriceBdt;
  final PackCategory category;
  final String? tagText;
  final int gpPointsEarned;
}
