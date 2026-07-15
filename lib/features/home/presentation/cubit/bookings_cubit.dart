import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../shared/repositories/booking_repository.dart';
import 'bookings_state.dart';

/// Cubit managing retrieval of user bookings.
class BookingsCubit extends Cubit<BookingsState> {
  final BookingRepository _bookingRepository;

  BookingsCubit(this._bookingRepository) : super(const BookingsInitial());

  /// Triggers a fetch for user bookings/activities and updates state.
  Future<void> loadBookings(String userId) async {
    emit(const BookingsLoading());
    try {
      final bookings = await _bookingRepository.getBookings(userId);
      emit(BookingsLoaded(bookings));
    } catch (e) {
      emit(BookingsError(e.toString()));
    }
  }

  /// Creates a new booking for the user and reloads the bookings.
  Future<void> bookCraftsman({
    required String customerId,
    required String craftsmanId,
    required double price,
  }) async {
    emit(const BookingsLoading());
    try {
      await _bookingRepository.createBooking(
        customerId: customerId,
        craftsmanId: craftsmanId,
        price: price,
      );
      // Reload updated bookings
      final bookings = await _bookingRepository.getBookings(customerId);
      emit(BookingsLoaded(bookings));
    } catch (e) {
      emit(BookingsError(e.toString()));
      rethrow;
    }
  }
}
