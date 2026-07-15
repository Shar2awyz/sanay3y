import '../models/craftsman_model.dart';

/// Repository interface definition for retrieving craftsmen.
abstract class CraftsmanRepository {
  /// Fetches a list of the top-rated craftsmen to display on the dashboard.
  Future<List<CraftsmanModel>> getTopRatedCraftsmen();

  /// Fetches available craftsmen specializing in a given category.
  Future<List<CraftsmanModel>> getCraftsmenByCategory(String categoryName);

  /// Fetches a single craftsman profile by their ID.
  Future<CraftsmanModel?> getCraftsmanById(String id);
}
