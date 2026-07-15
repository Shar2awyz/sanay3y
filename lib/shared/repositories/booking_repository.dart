import '../models/booking_model.dart';

/// The contract defining booking transactions behaviors in the repository layer.
abstract class BookingRepository {
  /// Fetches a list of bookings/activities for a specific user.
  Future<List<BookingModel>> getBookings(String userId);

  /// Creates a new service booking request with a craftsman.
  Future<void> createBooking({
    required String customerId,
    required String craftsmanId,
    required double price,
  });
}
