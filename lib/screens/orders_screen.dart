// lib/screens/orders_screen.dart
import 'package:flutter/material.dart';

import '../data/orders_store.dart';
import '../models/order.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final store = OrdersStore.instance;

  @override
  void initState() {
    super.initState();
    store.fetchMyOrders();
    store.addListener(_onChange);
  }

  @override
  void dispose() {
    store.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: RefreshIndicator(
        onRefresh: store.fetchMyOrders,
        child: Builder(
          builder: (_) {
            if (store.loading && store.myOrders.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (store.error != null && store.myOrders.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 24),
                  Center(child: Text('Gagal ambil order\n${store.error}')),
                ],
              );
            }
            return _OrderList(orders: store.myOrders);
          },
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  const _OrderList({required this.orders});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 24),
          Center(child: Text('Belum ada pesanan')),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final o = orders[i];
        final carName = o.car?.name ?? 'Mobil';
        final status = (o.paymentStatus ?? o.status).toUpperCase();
        return ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: Colors.white,
          leading: const Icon(Icons.receipt_long),
          title: Text(carName),
          subtitle: Text('Status: $status'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
          ),
        );
      },
    );
  }
}
