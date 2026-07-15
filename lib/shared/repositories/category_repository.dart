import '../models/category_model.dart';

/// Repository interface definition for retrieving service categories.
abstract class CategoryRepository {
  /// Fetches a list of all active categories.
  Future<List<CategoryModel>> getCategories();
}
