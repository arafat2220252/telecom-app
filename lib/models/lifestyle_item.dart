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
}
