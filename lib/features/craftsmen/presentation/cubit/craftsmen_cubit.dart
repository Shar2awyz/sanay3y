import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/repositories/craftsman_repository.dart';
import 'craftsmen_state.dart';

/// Cubit managing craftsman data loading.
class CraftsmenCubit extends Cubit<CraftsmenState> {
  final CraftsmanRepository _craftsmanRepository;

  CraftsmenCubit(this._craftsmanRepository) : super(const CraftsmenInitial());

  /// Triggers a fetch for top rated craftsmen and updates state.
  Future<void> loadTopRatedCraftsmen() async {
    emit(const CraftsmenLoading());
    try {
      final craftsmen = await _craftsmanRepository.getTopRatedCraftsmen();
      emit(CraftsmenLoaded(craftsmen));
    } catch (e) {
      emit(CraftsmenError(e.toString()));
    }
  }

  /// Triggers a fetch for craftsmen within a category name and updates state.
  Future<void> loadCraftsmenByCategory(String categoryName) async {
    emit(const CraftsmenLoading());
    try {
      final craftsmen = await _craftsmanRepository.getCraftsmenByCategory(categoryName);
      emit(CraftsmenLoaded(craftsmen));
    } catch (e) {
      emit(CraftsmenError(e.toString()));
    }
  }
}
