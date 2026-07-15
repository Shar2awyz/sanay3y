import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category_model.dart';
import '../data/mock_data.dart';
import 'category_repository.dart';

/// Concrete implementation of [CategoryRepository] fetching from Supabase with a fallback to mock data.
class CategoryRepositoryImpl implements CategoryRepository {
  final SupabaseClient _supabase;

  CategoryRepositoryImpl(this._supabase);

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final List<dynamic> response = await _supabase
          .from('categories')
          .select()
          .eq('is_active', true)
          .filter('deleted_at', 'is', null);

      if (response.isEmpty) {
        return mockCategories;
      }

      return response
          .map((json) => CategoryModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Logs the database fetch error (for developer visibility) and loads mock data
      print('Supabase categories query failed, returning fallback mock data: $e');
      return mockCategories;
    }
  }
}
