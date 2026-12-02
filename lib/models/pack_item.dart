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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'volumeText': volumeText,
      'validityText': validityText,
      'priceBdt': priceBdt,
      if (originalPriceBdt != null) 'originalPriceBdt': originalPriceBdt,
      'category': category.name,
      if (tagText != null) 'tagText': tagText,
      'gpPointsEarned': gpPointsEarned,
    };
  }

  factory PackItem.fromMap(Map<String, dynamic> map) {
    final categoryName = map['category'] as String? ?? PackCategory.internet.name;
    final resolvedCategory = PackCategory.values.firstWhere(
      (value) => value.name == categoryName,
      orElse: () => PackCategory.internet,
    );
    return PackItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      volumeText: map['volumeText'] as String? ?? '',
      validityText: map['validityText'] as String? ?? '',
      priceBdt: (map['priceBdt'] as num?)?.toDouble() ?? 0.0,
      originalPriceBdt: (map['originalPriceBdt'] as num?)?.toDouble(),
      category: resolvedCategory,
      tagText: map['tagText'] as String?,
      gpPointsEarned: (map['gpPointsEarned'] as num?)?.toInt() ?? 10,
    );
  }
}
