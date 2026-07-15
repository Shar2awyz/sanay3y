import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/craftsman_model.dart';
import '../data/mock_data.dart';
import 'craftsman_repository.dart';

/// Concrete implementation of [CraftsmanRepository] fetching from Supabase with fallbacks.
class CraftsmanRepositoryImpl implements CraftsmanRepository {
  final SupabaseClient _supabase;

  CraftsmanRepositoryImpl(this._supabase);

  @override
  Future<List<CraftsmanModel>> getTopRatedCraftsmen() async {
    try {
      // Query craftsman profiles joining core profiles
      final List<dynamic> response = await _supabase
          .from('craftsman_profiles')
          .select('''
            id,
            bio,
            experience_years,
            average_rating,
            is_online,
            profiles!inner(
              full_name,
              avatar_url,
              phone_number
            )
          ''')
          .order('average_rating', ascending: false)
          .limit(10);

      if (response.isEmpty) {
        return mockCraftsmen;
      }

      return response.map((json) {
        final profileData = json['profiles'] as Map<String, dynamic>? ?? {};
        return CraftsmanModel(
          id: (json['id'] ?? '') as String,
          name: (profileData['full_name'] ?? '') as String,
          rating: double.tryParse((json['average_rating'] ?? 0.0).toString()) ?? 0.0,
          experienceYears: int.tryParse((json['experience_years'] ?? 0).toString()) ?? 0,
          basePrice: 120.0, // Default fallback price if not joined
          profileImageUrl: (profileData['avatar_url'] ?? 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150') as String,
          sampleWorkImageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=400',
          portfolioCountBadge: '12 صورة',
          category: 'سباكة',
          isOnline: (json['is_online'] ?? false) as bool,
        );
      }).toList();
    } catch (e) {
      print('Supabase top rated query failed, returning mock top rated list: $e');
      return mockCraftsmen;
    }
  }

  @override
  Future<List<CraftsmanModel>> getCraftsmenByCategory(String categoryName) async {
    try {
      // Query craftsman profiles offering services in the given category
      final List<dynamic> response = await _supabase
          .from('craftsman_profiles')
          .select('''
            id,
            bio,
            experience_years,
            average_rating,
            is_online,
            profiles!inner(
              full_name,
              avatar_url,
              phone_number
            ),
            craftsman_services!inner(
              custom_price,
              services!inner(
                name,
                categories!inner(
                  name
                )
              )
            )
          ''');

      // Filter craftsmen locally if needed, checking the joined categories
      final parsedCraftsmen = response.map((json) {
        final profileData = json['profiles'] as Map<String, dynamic>? ?? {};
        final servicesList = json['craftsman_services'] as List<dynamic>? ?? [];
        
        String cCategory = categoryName;
        double customPrice = 120.0;
        
        if (servicesList.isNotEmpty) {
          final firstService = servicesList[0] as Map<String, dynamic>;
          customPrice = double.tryParse((firstService['custom_price'] ?? 120.0).toString()) ?? 120.0;
          final serviceDetails = firstService['services'] as Map<String, dynamic>? ?? {};
          final categoryDetails = serviceDetails['categories'] as Map<String, dynamic>? ?? {};
          cCategory = (categoryDetails['name'] ?? categoryName) as String;
        }

        return CraftsmanModel(
          id: (json['id'] ?? '') as String,
          name: (profileData['full_name'] ?? '') as String,
          rating: double.tryParse((json['average_rating'] ?? 0.0).toString()) ?? 0.0,
          experienceYears: int.tryParse((json['experience_years'] ?? 0).toString()) ?? 0,
          basePrice: customPrice,
          profileImageUrl: (profileData['avatar_url'] ?? 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150') as String,
          sampleWorkImageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=400',
          portfolioCountBadge: '5 صور',
          category: cCategory,
          isOnline: (json['is_online'] ?? false) as bool,
        );
      }).where((craftsman) => craftsman.category == categoryName).toList();

      if (parsedCraftsmen.isEmpty) {
        // Fall back to mock craftsmen filtered by category
        final fallbackList = mockCraftsmen.where((c) => c.category == categoryName).toList();
        if (fallbackList.isEmpty) {
          // If no mock craftsmen for this category, return all or a relevant subset
          return mockCraftsmen.take(3).toList();
        }
        return fallbackList;
      }

      return parsedCraftsmen;
    } catch (e) {
      print('Supabase category craftsmen query failed, returning filtered mock list: $e');
      final fallbackList = mockCraftsmen.where((c) => c.category == categoryName).toList();
      return fallbackList.isEmpty ? mockCraftsmen : fallbackList;
    }
  }

  @override
  Future<CraftsmanModel?> getCraftsmanById(String id) async {
    try {
      // Validate UUID format. If it is a mock string, skip database query and return mock data.
      if (!_isValidUuid(id)) {
        final matched = mockCraftsmen.where((c) => c.id == id).toList();
        return matched.isNotEmpty ? matched.first : mockCraftsmen.first;
      }

      final response = await _supabase
          .from('craftsman_profiles')
          .select('''
            id,
            bio,
            experience_years,
            average_rating,
            is_online,
            profiles!inner(
              full_name,
              avatar_url,
              phone_number
            )
          ''')
          .eq('id', id)
          .maybeSingle();

      if (response == null) {
        final matched = mockCraftsmen.where((c) => c.id == id).toList();
        return matched.isNotEmpty ? matched.first : mockCraftsmen.first;
      }

      final profileData = response['profiles'] as Map<String, dynamic>? ?? {};
      return CraftsmanModel(
        id: (response['id'] ?? '') as String,
        name: (profileData['full_name'] ?? '') as String,
        rating: double.tryParse((response['average_rating'] ?? 0.0).toString()) ?? 0.0,
        experienceYears: int.tryParse((response['experience_years'] ?? 0).toString()) ?? 0,
        basePrice: 150.0,
        profileImageUrl: (profileData['avatar_url'] ?? 'https://images.unsplash.com/photo-1540569014015-19a7be504e3a?w=150') as String,
        sampleWorkImageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?w=400',
        portfolioCountBadge: '15 صورة',
        category: 'سباكة',
        isOnline: (response['is_online'] ?? false) as bool,
        bio: (response['bio'] ?? '') as String,
        workingAreas: const ['القاهرة', 'الجيزة', 'الهرم', '6 أكتوبر', 'الشيخ زايد'],
        ratingCount: 290,
      );
    } catch (e) {
      print('Supabase getCraftsmanById query failed, returning mock fallback: $e');
      final matched = mockCraftsmen.where((c) => c.id == id).toList();
      return matched.isNotEmpty ? matched.first : mockCraftsmen.first;
    }
  }

  /// Helper to check if a string is a valid UUID format.
  bool _isValidUuid(String id) {
    final uuidRegExp = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
    );
    return uuidRegExp.hasMatch(id);
  }
}
