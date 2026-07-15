import '../../../../shared/models/craftsman_model.dart';

/// Base class representing state variations of the craftsmen loader.
abstract class CraftsmenState {
  const CraftsmenState();
}

/// Initial state prior to fetching craftsmen.
class CraftsmenInitial extends CraftsmenState {
  const CraftsmenInitial();
}

/// State emitted while fetching craftsmen.
class CraftsmenLoading extends CraftsmenState {
  const CraftsmenLoading();
}

/// State emitted when craftsmen have been successfully loaded.
class CraftsmenLoaded extends CraftsmenState {
  final List<CraftsmanModel> craftsmen;

  const CraftsmenLoaded(this.craftsmen);
}

/// State emitted when fetching craftsmen encounters an error.
class CraftsmenError extends CraftsmenState {
  final String message;

  const CraftsmenError(this.message);
}
