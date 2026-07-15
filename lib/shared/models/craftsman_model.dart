/// Client-side data model representing a craftsman.
class CraftsmanModel {
  final String id;
  final String name;
  final double rating;
  final int experienceYears;
  final double basePrice;
  final String profileImageUrl;
  final String sampleWorkImageUrl;
  final String portfolioCountBadge;
  final String category;
  final bool isOnline;
  final String bio;
  final List<String> workingAreas;
  final int ratingCount;

  const CraftsmanModel({
    required this.id,
    required this.name,
    required this.rating,
    required this.experienceYears,
    required this.basePrice,
    required this.profileImageUrl,
    required this.sampleWorkImageUrl,
    this.portfolioCountBadge = '3 صور',
    required this.category,
    this.isOnline = false,
    this.bio = '',
    this.workingAreas = const [],
    this.ratingCount = 0,
  });

  /// Decodes a craftsman profile combined from profile and craftsman_profile table fields.
  factory CraftsmanModel.fromJson(Map<String, dynamic> json) {
    // Extract nested profiles data if it exists (e.g. profiles!inner)
    final profileData = json['profiles'] as Map<String, dynamic>? ?? json;

    final id = (json['id'] ?? profileData['id'] ?? '') as String;
    final name = (profileData['full_name'] ?? json['name'] ?? '') as String;
    final double parsedRating = double.tryParse((json['average_rating'] ?? json['rating'] ?? 0.0).toString()) ?? 0.0;
    final int parsedExp = int.tryParse((json['experience_years'] ?? json['experienceYears'] ?? 0).toString()) ?? 0;
    final double parsedPrice = double.tryParse((json['base_price'] ?? json['custom_price'] ?? 100.0).toString()) ?? 100.0;
    final profileUrl = (profileData['avatar_url'] ?? json['profile_url'] ?? json['profileUrl'] ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150') as String;
    
    // Provide nice Unsplash placeholders if not set in DB
    final sampleUrl = (json['sample_work_url'] ?? json['sampleWorkUrl'] ?? 'https://images.unsplash.com/photo-1581094794329-c8112a89af12?w=400') as String;
    final badge = (json['badge'] ?? json['portfolioCountBadge'] ?? '5 صور') as String;
    final categoryName = (json['category'] ?? '') as String;
    final online = (json['is_online'] ?? false) as bool;
    final bioText = (json['bio'] ?? '') as String;
    final areas = (json['working_areas'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [];
    final int rCount = int.tryParse((json['rating_count'] ?? json['ratingCount'] ?? 0).toString()) ?? 0;

    return CraftsmanModel(
      id: id,
      name: name,
      rating: parsedRating,
      experienceYears: parsedExp,
      basePrice: parsedPrice,
      profileImageUrl: profileUrl,
      sampleWorkImageUrl: sampleUrl,
      portfolioCountBadge: badge,
      category: categoryName,
      isOnline: online,
      bio: bioText,
      workingAreas: areas,
      ratingCount: rCount,
    );
  }

  /// Encodes a craftsman profile back to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rating': rating,
      'experience_years': experienceYears,
      'base_price': basePrice,
      'profile_url': profileImageUrl,
      'sample_work_url': sampleWorkImageUrl,
      'portfolioCountBadge': portfolioCountBadge,
      'category': category,
      'is_online': isOnline,
      'bio': bio,
      'working_areas': workingAreas,
      'rating_count': ratingCount,
    };
  }
}
