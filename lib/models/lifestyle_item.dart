class LifestyleItem {
  const LifestyleItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    this.badgeText,
    this.priceText = 'Free',
    this.isSubscribed = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String? badgeText;
  final String priceText;
  final bool isSubscribed;

  LifestyleItem copyWith({bool? isSubscribed}) {
    return LifestyleItem(
      id: id,
      title: title,
      subtitle: subtitle,
      category: category,
      badgeText: badgeText,
      priceText: priceText,
      isSubscribed: isSubscribed ?? this.isSubscribed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'category': category,
      if (badgeText != null) 'badgeText': badgeText,
      'priceText': priceText,
      'isSubscribed': isSubscribed,
    };
  }

  factory LifestyleItem.fromMap(Map<String, dynamic> map) {
    return LifestyleItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      category: map['category'] as String? ?? '',
      badgeText: map['badgeText'] as String?,
      priceText: map['priceText'] as String? ?? 'Free',
      isSubscribed: map['isSubscribed'] as bool? ?? false,
    );
  }
}
