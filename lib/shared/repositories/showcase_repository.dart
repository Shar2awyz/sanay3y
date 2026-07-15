import '../models/showcase_item_model.dart';

/// Repository interface definition for retrieving showcase/portfolio works.
abstract class ShowcaseRepository {
  /// Fetches completed works from Supabase (or fallback mock data).
  Future<List<ShowcaseItemModel>> getShowcaseItems();
}
