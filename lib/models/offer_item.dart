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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'discountTag': discountTag,
      if (packId != null) 'packId': packId,
    };
  }

  factory OfferItem.fromMap(Map<String, dynamic> map) {
    return OfferItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      discountTag: map['discountTag'] as String? ?? '',
      packId: map['packId'] as String?,
    );
  }
}
