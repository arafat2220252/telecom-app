class QuickAction {
  const QuickAction({
    required this.id,
    required this.title,
    required this.iconName,
    this.badgeText,
  });

  final String id;
  final String title;
  final String iconName;
  final String? badgeText;
}
