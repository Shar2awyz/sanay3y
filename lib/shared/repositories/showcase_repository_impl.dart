import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/showcase_item_model.dart';
import '../data/mock_data.dart';
import 'showcase_repository.dart';

/// Concrete implementation of [ShowcaseRepository] fetching from Supabase with fallbacks.
class ShowcaseRepositoryImpl implements ShowcaseRepository {
  final SupabaseClient _supabase;

  ShowcaseRepositoryImpl(this._supabase);

  @override
  Future<List<ShowcaseItemModel>> getShowcaseItems() async {
    try {
      // Attempt to query a hypothetical 'showcase_items' table
      final List<dynamic> response = await _supabase
          .from('showcase_items')
          .select('*');

      if (response.isEmpty) {
        return mockShowcaseItems;
      }

      return response.map((json) => ShowcaseItemModel.fromJson(json)).toList();
    } catch (e) {
      print('Supabase showcase query failed, returning mock showcase list: $e');
      return mockShowcaseItems;
    }
  }
}
