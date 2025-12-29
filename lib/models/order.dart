// lib/models/order.dart
import 'car.dart';

class Order {
  final int id;
  final int userId;
  final int carId;

  final DateTime startDate;
  final DateTime endDate;
  final String pickupLocation;
  final String? note;

  /// unpaid | rented | finished (sesuai backend orders.status)
  final String status;

  /// pending | paid | expired | failed | unpaid (sesuai backend payment_status)
  final String? paymentStatus;
  final String? paymentMethod;
  final String? paymentReference;
  final String? paymentCheckoutUrl;

  final int? rating;

  final DateTime? createdAt;
  final DateTime? paymentExpiredAt;

  // Optional perhitungan dari endpoint detail
  final int? days;
  final int? subtotal;
  final int? tripFee;
  final int? total;

  final Car? car;

  const Order({
    required this.id,
    required this.userId,
    required this.carId,
    required this.startDate,
    required this.endDate,
    required this.pickupLocation,
    this.note,
    required this.status,
    this.paymentStatus,
    this.paymentMethod,
    this.paymentReference,
    this.paymentCheckoutUrl,
    this.rating,
    this.createdAt,
    this.paymentExpiredAt,
    this.days,
    this.subtotal,
    this.tripFee,
    this.total,
    this.car,
  });

  static DateTime _parseDate(dynamic v) {
    if (v == null) return DateTime.now();
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString()) ?? DateTime.now();
  }

  factory Order.fromMyOrdersJson(Map<String, dynamic> json) {
    // /api/orders/my hasilnya gabungan o.* + car_name + image_path + price_per_day
    final car = Car(
      id: (json['car_id'] as num).toInt(),
      name: (json['car_name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      pricePerDay: (json['price_per_day'] as num?)?.toInt() ?? 0,
      imagePath: json['image_path']?.toString(),
    );

    return Order(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      carId: (json['car_id'] as num).toInt(),
      startDate: _parseDate(json['start_date']),
      endDate: _parseDate(json['end_date']),
      pickupLocation: (json['pickup_location'] ?? '').toString(),
      note: json['note']?.toString(),
      status: (json['status'] ?? 'unpaid').toString(),
      paymentStatus: json['payment_status']?.toString(),
      paymentMethod: json['payment_method']?.toString(),
      paymentReference: json['payment_reference']?.toString(),
      paymentCheckoutUrl: json['payment_checkout_url']?.toString(),
      rating: json['rating'] == null ? null : (json['rating'] as num).toInt(),
      createdAt: json['created_at'] == null ? null : _parseDate(json['created_at']),
      paymentExpiredAt: json['payment_expired_at'] == null ? null : _parseDate(json['payment_expired_at']),
      car: car,
    );
  }

  factory Order.fromDetailJson(Map<String, dynamic> json) {
    final carJson = json['car'] as Map<String, dynamic>?;
    final car = carJson == null
        ? null
        : Car(
            id: (carJson['id'] as num).toInt(),
            name: (carJson['name'] ?? '').toString(),
            category: (carJson['category'] ?? '').toString(),
            pricePerDay: (carJson['pricePerDay'] as num?)?.toInt() ??
                (carJson['price_per_day'] as num?)?.toInt() ??
                0,
            imagePath: carJson['image']?.toString() ?? carJson['image_path']?.toString(),
          );

    return Order(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      carId: (json['car_id'] as num?)?.toInt() ?? (carJson?['id'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'unpaid').toString(),
      rating: json['rating'] == null ? null : (json['rating'] as num).toInt(),
      startDate: _parseDate(json['startDate'] ?? json['start_date']),
      endDate: _parseDate(json['endDate'] ?? json['end_date']),
      pickupLocation: (json['pickupLocation'] ?? json['pickup_location'] ?? '').toString(),
      note: json['note']?.toString(),
      createdAt: json['createdAt'] == null ? null : _parseDate(json['createdAt']),
      paymentExpiredAt: json['paymentExpiredAt'] == null ? null : _parseDate(json['paymentExpiredAt']),
      days: json['days'] == null ? null : (json['days'] as num).toInt(),
      subtotal: json['subtotal'] == null ? null : (json['subtotal'] as num).toInt(),
      tripFee: json['tripFee'] == null ? null : (json['tripFee'] as num).toInt(),
      total: json['total'] == null ? null : (json['total'] as num).toInt(),
      paymentStatus: json['payment_status']?.toString(),
      paymentMethod: json['payment_method']?.toString(),
      paymentReference: json['payment_reference']?.toString(),
      paymentCheckoutUrl: json['payment_checkout_url']?.toString(),
      car: car,
    );
  }

  Order copyWith({
    String? status,
    String? paymentStatus,
    String? paymentCheckoutUrl,
    String? paymentReference,
    String? paymentMethod,
    int? rating,
  }) {
    return Order(
      id: id,
      userId: userId,
      carId: carId,
      startDate: startDate,
      endDate: endDate,
      pickupLocation: pickupLocation,
      note: note,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentCheckoutUrl: paymentCheckoutUrl ?? this.paymentCheckoutUrl,
      paymentReference: paymentReference ?? this.paymentReference,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      rating: rating ?? this.rating,
      createdAt: createdAt,
      paymentExpiredAt: paymentExpiredAt,
      days: days,
      subtotal: subtotal,
      tripFee: tripFee,
      total: total,
      car: car,
    );
  }
}
