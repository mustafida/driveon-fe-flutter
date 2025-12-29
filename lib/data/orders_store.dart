// lib/data/orders_store.dart
import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../utils/api_client.dart';

class OrdersStore extends ChangeNotifier {
  OrdersStore._();
  static final OrdersStore instance = OrdersStore._();

  final List<Order> _myOrders = [];
  bool _loading = false;
  String? _error;

  List<Order> get myOrders => List.unmodifiable(_myOrders);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchMyOrders() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final json = await ApiClient.instance.get('/api/orders/my', auth: true);
      final list = (json as List).cast<dynamic>();
      _myOrders
        ..clear()
        ..addAll(list.map((e) => Order.fromMyOrdersJson(Map<String, dynamic>.from(e))));
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Order> fetchOrderDetail(int orderId) async {
    final json = await ApiClient.instance.get('/api/orders/$orderId', auth: true);
    return Order.fromDetailJson(Map<String, dynamic>.from(json as Map));
  }

  Future<int> createOrder({
    required int carId,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupLocation,
    String? note,
  }) async {
    final json = await ApiClient.instance.post(
      '/api/orders',
      auth: true,
      body: {
        'car_id': carId,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'pickup_location': pickupLocation,
        'note': note ?? '',
      },
    );

    final map = Map<String, dynamic>.from(json as Map);
    final orderId = (map['orderId'] as num).toInt();

    // refresh list biar langsung muncul
    await fetchMyOrders();
    return orderId;
  }

  Future<void> submitReview({
    required int orderId,
    required int rating,
    required String review,
  }) async {
    await ApiClient.instance.post(
      '/api/orders/$orderId/review',
      auth: true,
      body: {'rating': rating, 'review': review},
    );
    await fetchMyOrders();
  }

  /// Tripay: create transaction untuk order ini
  /// return checkoutUrl
  Future<String> createTripayTransaction({
    required int orderId,
    required String methodCode,
  }) async {
    final json = await ApiClient.instance.post(
      '/api/payments/tripay',
      auth: true,
      body: {'orderId': orderId, 'method': methodCode},
    );
    final map = Map<String, dynamic>.from(json as Map);
    return (map['checkoutUrl'] ?? '').toString();
  }

  Future<List<Map<String, dynamic>>> fetchTripayChannels() async {
    final json = await ApiClient.instance.get('/api/payments/tripay/channels');
    final list = (json as List).cast<dynamic>();
    return list.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}
