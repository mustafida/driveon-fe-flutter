// lib/data/car_store.dart
import 'package:flutter/foundation.dart';

import '../models/car.dart';
import '../utils/api_client.dart';

class CarStore extends ChangeNotifier {
  CarStore._();
  static final CarStore instance = CarStore._();

  final List<Car> _cars = [];
  bool _loading = false;
  String? _error;

  List<Car> get cars => List.unmodifiable(_cars);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchCars() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final json = await ApiClient.instance.get('/api/cars');
      final list = (json as List).cast<dynamic>();
      _cars
        ..clear()
        ..addAll(list.map((e) => Car.fromJson(Map<String, dynamic>.from(e))));
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Car? findById(int id) {
    try {
      return _cars.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
