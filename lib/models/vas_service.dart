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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priceText': priceText,
      'category': category,
      'isActive': isActive,
    };
  }

  factory VasService.fromMap(Map<String, dynamic> map) {
    return VasService(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      priceText: map['priceText'] as String? ?? '',
      category: map['category'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? false,
    );
  }
}
