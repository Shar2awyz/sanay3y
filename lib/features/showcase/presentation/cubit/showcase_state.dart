import '../../../../shared/models/showcase_item_model.dart';

/// Base state for showcase feature.
abstract class ShowcaseState {
  const ShowcaseState();
}

class ShowcaseInitial extends ShowcaseState {
  const ShowcaseInitial();
}

class ShowcaseLoading extends ShowcaseState {
  const ShowcaseLoading();
}

class ShowcaseLoaded extends ShowcaseState {
  final List<ShowcaseItemModel> items;
  final String activeFilter;

  const ShowcaseLoaded(this.items, {this.activeFilter = 'الكل'});
}

class ShowcaseError extends ShowcaseState {
  final String message;

  const ShowcaseError(this.message);
}
