// lib/screens/order_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/orders_store.dart';
import '../models/order.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final store = OrdersStore.instance;
  Order? order;
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final o = await store.fetchOrderDetail(widget.orderId);
      setState(() => order = o);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _payWithTripay() async {
    // 1) ambil channel dari backend
    List<Map<String, dynamic>> channels = [];
    try {
      channels = await store.fetchTripayChannels();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal ambil channel: $e')),
      );
      return;
    }

    if (!mounted) return;

    // 2) pilih channel
    final picked = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: channels.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (ctx, i) {
            final c = channels[i];
            final name = (c['name'] ?? '').toString();
            final code = (c['code'] ?? '').toString();
            final group = (c['group'] ?? '').toString();
            return ListTile(
              title: Text(name),
              subtitle: Text('$group • $code'),
              onTap: () => Navigator.pop(ctx, c),
            );
          },
        );
      },
    );

    if (picked == null) return;

    // 3) create transaction
    try {
      final checkoutUrl = await store.createTripayTransaction(
        orderId: widget.orderId,
        methodCode: picked['code'].toString(),
      );

      if (!mounted) return;

      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Checkout URL (Tripay)'),
          content: SelectableText(checkoutUrl.isEmpty ? '-' : checkoutUrl),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: checkoutUrl));
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Link dicopy ke clipboard')),
                );
              },
              child: const Text('Copy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );

      // refresh detail biar status/payment url kebaca
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal buat transaksi: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = order;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (loading) const Center(child: Padding(
              padding: EdgeInsets.only(top: 24),
              child: CircularProgressIndicator(),
            )),
            if (!loading && error != null) ...[
              const SizedBox(height: 24),
              Text('Error: $error'),
            ],
            if (!loading && o != null) ...[
              Text(o.car?.name ?? 'Mobil', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text('Order ID: ${o.id}'),
              const SizedBox(height: 8),
              Text('Tanggal: ${o.startDate.toLocal()}  →  ${o.endDate.toLocal()}'),
              const SizedBox(height: 8),
              Text('Lokasi jemput: ${o.pickupLocation}'),
              if ((o.note ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Catatan: ${o.note}'),
              ],
              const Divider(height: 32),
              _Row(label: 'Status Order', value: o.status),
              _Row(label: 'Status Payment', value: o.paymentStatus ?? '-'),
              _Row(label: 'Metode', value: o.paymentMethod ?? '-'),
              if (o.total != null) _Row(label: 'Total', value: 'Rp ${o.total}'),
              if ((o.paymentCheckoutUrl ?? '').isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Checkout URL:'),
                SelectableText(o.paymentCheckoutUrl!),
              ],
              const SizedBox(height: 20),
              if ((o.paymentStatus ?? '').toLowerCase() != 'paid')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _payWithTripay,
                    child: const Text('Bayar (Tripay)'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(label)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
