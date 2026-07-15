import 'craftsman_model.dart';

/// The status options for a booking, matching database enums.
enum BookingStatus {
  pendingMatching,
  offered,
  accepted,
  arriving,
  inProgress,
  completed,
  cancelled,
  disputed,
}

/// Helper extension to map [BookingStatus] to UI elements and Arabic labels.
extension BookingStatusExtension on BookingStatus {
  String get labelInArabic {
    switch (this) {
      case BookingStatus.pendingMatching:
        return 'قيد البحث عن فني';
      case BookingStatus.offered:
        return 'تم تقديم عرض';
      case BookingStatus.accepted:
        return 'مقبول';
      case BookingStatus.arriving:
        return 'جاري الوصول';
      case BookingStatus.inProgress:
        return 'قيد التنفيذ';
      case BookingStatus.completed:
        return 'مكتمل';
      case BookingStatus.cancelled:
        return 'ملغي';
      case BookingStatus.disputed:
        return 'قيد النزاع';
    }
  }

  /// Check if the status is active / in progress
  bool get isInProgress {
    return this == BookingStatus.accepted ||
        this == BookingStatus.arriving ||
        this == BookingStatus.inProgress ||
        this == BookingStatus.pendingMatching ||
        this == BookingStatus.offered;
  }

  /// Check if the status is completed
  bool get isCompleted {
    return this == BookingStatus.completed;
  }

  /// Check if the status is cancelled
  bool get isCancelled {
    return this == BookingStatus.cancelled;
  }
}

/// Client-side data model representing a service booking request.
class BookingModel {
  final String id;
  final String customerId;
  final CraftsmanModel? craftsman;
  final String serviceName; // e.g. "سباكة" (Plumbing)
  final BookingStatus status;
  final double price;
  final DateTime? scheduledAt;
  final DateTime createdAt;

  const BookingModel({
    required this.id,
    required this.customerId,
    this.craftsman,
    required this.serviceName,
    required this.status,
    required this.price,
    this.scheduledAt,
    required this.createdAt,
  });

  /// Parse booking from Supabase JSON response
  factory BookingModel.fromJson(Map<String, dynamic> json, {CraftsmanModel? craftsman}) {
    BookingStatus parseStatus(String? statusStr) {
      switch (statusStr) {
        case 'pending_matching':
          return BookingStatus.pendingMatching;
        case 'offered':
          return BookingStatus.offered;
        case 'accepted':
          return BookingStatus.accepted;
        case 'arriving':
          return BookingStatus.arriving;
        case 'in_progress':
          return BookingStatus.inProgress;
        case 'completed':
          return BookingStatus.completed;
        case 'cancelled':
          return BookingStatus.cancelled;
        case 'disputed':
          return BookingStatus.disputed;
        default:
          return BookingStatus.pendingMatching;
      }
    }

    final statusString = json['status'] as String?;
    
    // Parse service name from nested relation if available
    final servicesData = json['services'] as Map<String, dynamic>?;
    final categoryData = servicesData?['categories'] as Map<String, dynamic>?;
    final sName = (categoryData?['name'] ?? servicesData?['name'] ?? json['service_name'] ?? '') as String;

    return BookingModel(
      id: (json['id'] ?? '') as String,
      customerId: (json['customer_id'] ?? '') as String,
      craftsman: craftsman,
      serviceName: sName,
      status: parseStatus(statusString),
      price: double.tryParse((json['price'] ?? 0.0).toString()) ?? 0.0,
      scheduledAt: json['scheduled_at'] != null ? DateTime.tryParse(json['scheduled_at'] as String) : null,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  /// Creates a copy of the booking with updated properties.
  BookingModel copyWith({
    String? id,
    String? customerId,
    CraftsmanModel? craftsman,
    String? serviceName,
    BookingStatus? status,
    double? price,
    DateTime? scheduledAt,
    DateTime? createdAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      craftsman: craftsman ?? this.craftsman,
      serviceName: serviceName ?? this.serviceName,
      status: status ?? this.status,
      price: price ?? this.price,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert model back to JSON map
  Map<String, dynamic> toJson() {
    String statusStr() {
      switch (status) {
        case BookingStatus.pendingMatching:
          return 'pending_matching';
        case BookingStatus.offered:
          return 'offered';
        case BookingStatus.accepted:
          return 'accepted';
        case BookingStatus.arriving:
          return 'arriving';
        case BookingStatus.inProgress:
          return 'in_progress';
        case BookingStatus.completed:
          return 'completed';
        case BookingStatus.cancelled:
          return 'cancelled';
        case BookingStatus.disputed:
          return 'disputed';
      }
    }

    return {
      'id': id,
      'customer_id': customerId,
      'service_name': serviceName,
      'status': statusStr(),
      'price': price,
      'scheduled_at': scheduledAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
