import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/repositories/category_repository.dart';
import 'categories_state.dart';

/// Cubit managing category data retrieval.
class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoryRepository _categoryRepository;

  CategoriesCubit(this._categoryRepository) : super(const CategoriesInitial());

  /// Triggers a fetch for categories and updates state.
  Future<void> loadCategories() async {
    emit(const CategoriesLoading());
    try {
      final categories = await _categoryRepository.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError(e.toString()));
    }
  }
}
