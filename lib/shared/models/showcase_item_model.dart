/// Client-side data model representing a portfolio or showcase item/work.
class ShowcaseItemModel {
  final String id;
  final String craftsmanId;
  final String imageUrl;
  final String category;
  final bool isBeforeAfter;

  const ShowcaseItemModel({
    required this.id,
    required this.craftsmanId,
    required this.imageUrl,
    required this.category,
    this.isBeforeAfter = false,
  });

  /// Decodes a showcase item from JSON.
  factory ShowcaseItemModel.fromJson(Map<String, dynamic> json) {
    return ShowcaseItemModel(
      id: (json['id'] ?? '') as String,
      craftsmanId: (json['craftsman_id'] ?? '') as String,
      imageUrl: (json['image_url'] ?? '') as String,
      category: (json['category'] ?? '') as String,
      isBeforeAfter: (json['is_before_after'] ?? false) as bool,
    );
  }

  /// Encodes a showcase item to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'craftsman_id': craftsmanId,
      'image_url': imageUrl,
      'category': category,
      'is_before_after': isBeforeAfter,
    };
  }
}
