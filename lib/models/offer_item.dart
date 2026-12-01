class OfferItem {
  const OfferItem({
    required this.id,
    required this.title,
    required this.description,
    required this.discountTag,
    this.packId,
  });

  final String id;
  final String title;
  final String description;
  final String discountTag;
  final String? packId;
}
