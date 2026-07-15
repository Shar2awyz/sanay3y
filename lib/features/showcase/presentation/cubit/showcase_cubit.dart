import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/repositories/showcase_repository.dart';
import 'showcase_state.dart';

/// Cubit managing showcase portfolio data loading and filtering.
class ShowcaseCubit extends Cubit<ShowcaseState> {
  final ShowcaseRepository _showcaseRepository;

  ShowcaseCubit(this._showcaseRepository) : super(const ShowcaseInitial());

  /// Loads showcase items from the repository.
  Future<void> loadShowcaseItems() async {
    emit(const ShowcaseLoading());
    try {
      final items = await _showcaseRepository.getShowcaseItems();
      emit(ShowcaseLoaded(items, activeFilter: 'الكل'));
    } catch (e) {
      emit(ShowcaseError(e.toString()));
    }
  }

  /// Updates the active category filter for portfolio items.
  void filterShowcase(String filter) {
    if (state is ShowcaseLoaded) {
      final loadedState = state as ShowcaseLoaded;
      emit(ShowcaseLoaded(loadedState.items, activeFilter: filter));
    }
  }
}
