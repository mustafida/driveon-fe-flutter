// lib/models/car.dart
class Car {
  final int id;
  final String name;
  final String category;
  final int pricePerDay;
  final String imagePath;

  // optional (biar tidak merah kalau backend/dummy beda)
  final String? description;
  final String? brand;
  final String? seatInfo;
  final String? color;
  final String? transmission;
  final String? year;
  final String? plate;
  final String? type;

  const Car({
    this.id = 0,
    required this.name,
    required this.category,
    required this.pricePerDay,
    required this.imagePath,
    this.description,
    this.brand,
    this.seatInfo,
    this.color,
    this.transmission,
    this.year,
    this.plate,
    this.type,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v == null) return 0;
      if (v is int) return v;
      return int.tryParse(v.toString()) ?? 0;
    }

    return Car(
      id: parseInt(json['id']),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      pricePerDay: parseInt(json['price_per_day'] ?? json['pricePerDay']),
      imagePath: (json['image_path'] ?? json['imagePath'] ?? '').toString(),
      description: json['description']?.toString(),
      brand: json['brand']?.toString(),
      seatInfo: json['seat_info']?.toString(),
      color: json['color']?.toString(),
      transmission: json['transmission']?.toString(),
      year: json['year']?.toString(),
      plate: json['plate']?.toString(),
      type: json['type']?.toString(),
    );
  }
}
