class VasService {
  const VasService({
    required this.id,
    required this.title,
    required this.description,
    required this.priceText,
    required this.category,
    required this.isActive,
  });

  final String id;
  final String title;
  final String description;
  final String priceText;
  final String category;
  final bool isActive;

  VasService copyWith({bool? isActive}) {
    return VasService(
      id: id,
      title: title,
      description: description,
      priceText: priceText,
      category: category,
      isActive: isActive ?? this.isActive,
    );
  }
}
