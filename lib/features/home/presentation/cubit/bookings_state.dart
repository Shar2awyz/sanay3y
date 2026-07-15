import '../../../../shared/models/booking_model.dart';

/// Base class representing state variations of the bookings loader.
abstract class BookingsState {
  const BookingsState();
}

/// Initial state prior to fetching bookings.
class BookingsInitial extends BookingsState {
  const BookingsInitial();
}

/// State emitted while fetching bookings from the database.
class BookingsLoading extends BookingsState {
  const BookingsLoading();
}

/// State emitted when bookings have been successfully loaded.
class BookingsLoaded extends BookingsState {
  final List<BookingModel> bookings;

  const BookingsLoaded(this.bookings);
}

/// State emitted when fetching bookings encounters an error.
class BookingsError extends BookingsState {
  final String message;

  const BookingsError(this.message);
}
