// lib/screens/car_detail_screen.dart
import 'package:flutter/material.dart';

import '../data/car_store.dart';
import '../models/car.dart';
import 'booking_screen.dart';

class CarDetailScreen extends StatelessWidget {
  final int carId;
  const CarDetailScreen({super.key, required this.carId});

  @override
  Widget build(BuildContext context) {
    final Car? car = CarStore.instance.findById(carId);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Mobil')),
      body: car == null
          ? const Center(child: Text('Data mobil tidak ditemukan'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(car.name, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('${car.category} • Rp ${car.pricePerDay}/hari'),
                  const SizedBox(height: 16),
                  _InfoRow(label: 'Kursi', value: car.seats?.toString() ?? '-'),
                  _InfoRow(label: 'Transmisi', value: car.transmission ?? '-'),
                  _InfoRow(label: 'Tahun', value: car.year?.toString() ?? '-'),
                  _InfoRow(label: 'Plat', value: car.plateNumber ?? '-'),
                  _InfoRow(label: 'Warna', value: car.color ?? '-'),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BookingScreen(car: car)),
                        );
                      },
                      child: const Text('Pesan Sekarang'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(label)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
