// lib/screens/home_screen.dart
import 'package:flutter/material.dart';

import '../data/car_store.dart';
import '../models/car.dart';
import 'car_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final store = CarStore.instance;

  @override
  void initState() {
    super.initState();
    // ambil data dari backend
    store.fetchCars();
    store.addListener(_onStoreChange);
  }

  @override
  void dispose() {
    store.removeListener(_onStoreChange);
    super.dispose();
  }

  void _onStoreChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DriveOn')),
      body: RefreshIndicator(
        onRefresh: store.fetchCars,
        child: Builder(
          builder: (_) {
            if (store.loading && store.cars.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (store.error != null && store.cars.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 24),
                  Center(child: Text('Gagal ambil data mobil\n${store.error}')),
                ],
              );
            }
            return _CarList(cars: store.cars);
          },
        ),
      ),
    );
  }
}

class _CarList extends StatelessWidget {
  final List<Car> cars;
  const _CarList({required this.cars});

  @override
  Widget build(BuildContext context) {
    if (cars.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 24),
          Center(child: Text('Belum ada data mobil')),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: cars.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final c = cars[i];
        return ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: Colors.white,
          leading: const Icon(Icons.directions_car),
          title: Text(c.name),
          subtitle: Text('${c.category} • Rp ${c.pricePerDay}/hari'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CarDetailScreen(carId: c.id)),
            );
          },
        );
      },
    );
  }
}
