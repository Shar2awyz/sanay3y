import '../../../../shared/models/category_model.dart';

/// Base class representing state variations of the categories loader.
abstract class CategoriesState {
  const CategoriesState();
}

/// Initial state prior to fetching categories.
class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

/// State emitted while fetching categories from the database.
class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

/// State emitted when categories have been successfully loaded.
class CategoriesLoaded extends CategoriesState {
  final List<CategoryModel> categories;

  const CategoriesLoaded(this.categories);
}

/// State emitted when fetching categories encounters an error.
class CategoriesError extends CategoriesState {
  final String message;

  const CategoriesError(this.message);
}
