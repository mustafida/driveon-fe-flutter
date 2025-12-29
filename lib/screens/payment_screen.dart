import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../utils/api_config.dart';
import '../utils/format_price.dart';
import '../utils/token_storage.dart';
import 'payment_method_screen.dart';

class PaymentScreen extends StatefulWidget {
  final int orderId;

  const PaymentScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const primaryBlue = Color(0xFF0066FF);

  bool _loading = true;
  String? _error;

  Map<String, dynamic>? _orderDetail;
  List<PaymentChannel> _channels = [];

  String? _selectedMethodCode; // contoh: QRIS2, OVO

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Token belum ada. Login dulu ya.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<void> _loadAll() async {
    try {
      setState(() {
        _loading = true;
        _error = null;
      });

      final headers = await _authHeaders();

      // 1) detail order
      final odRes = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/orders/${widget.orderId}'),
        headers: headers,
      );
      final odJson = jsonDecode(odRes.body);
      if (odRes.statusCode != 200) {
        throw Exception(odJson['message'] ?? 'Gagal ambil detail order');
      }

      // 2) channels
      final chRes = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/payments/tripay/channels'),
        headers: headers,
      );
      final chJson = jsonDecode(chRes.body);
      if (chRes.statusCode != 200) {
        throw Exception(chJson['message'] ?? 'Gagal ambil channel pembayaran');
      }

      final channels = (chJson as List)
          .map((e) => PaymentChannel.fromJson(e as Map<String, dynamic>))
          .toList();

      setState(() {
        _orderDetail = odJson as Map<String, dynamic>;
        _channels = channels;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _fmtDate(String isoOrAny) {
    try {
      final d = DateTime.parse(isoOrAny);
      final hh = d.hour.toString().padLeft(2, '0');
      final mm = d.minute.toString().padLeft(2, '0');
      return '${d.day}/${d.month}/${d.year} $hh:$mm';
    } catch (_) {
      return isoOrAny;
    }
  }

  Future<void> _openMethodPicker() async {
    if (_channels.isEmpty) return;

    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentMethodScreen(
          channels: _channels,
          initialCode: _selectedMethodCode,
        ),
      ),
    );

    if (!mounted) return;
    if (result != null && result.isNotEmpty) {
      setState(() => _selectedMethodCode = result);
    }
  }

  Future<void> _confirmPayment() async {
    try {
      final headers = await _authHeaders();

      final res = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/payments/tripay'),
        headers: headers,
        body: jsonEncode({
          'orderId': widget.orderId,
          'method': _selectedMethodCode,
        }),
      );

      final json = jsonDecode(res.body);
      if (res.statusCode != 200) {
        throw Exception(json['error'] ?? json['message'] ?? 'Gagal membuat transaksi Tripay');
      }

      final checkoutUrl = String(json['checkoutUrl'] ?? '');
      if (checkoutUrl.isEmpty) throw Exception('checkoutUrl kosong dari backend');

      final uri = Uri.parse(checkoutUrl);
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw Exception('Gagal membuka checkoutUrl. Copy manual: $checkoutUrl');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Selesaikan Pembayaran'),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadAll,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final od = _orderDetail!;
    final car = (od['car'] as Map<String, dynamic>?);

    final total = (od['total'] is num) ? (od['total'] as num).toInt() : 0;
    final days = (od['days'] is num) ? (od['days'] as num).toInt() : 0;
    final subtotal = (od['subtotal'] is num) ? (od['subtotal'] as num).toInt() : 0;
    final tripFee = (od['tripFee'] is num) ? (od['tripFee'] as num).toInt() : 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Selesaikan Pembayaran',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // card order
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          String(car?['name'] ?? 'Mobil'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Text('Tanggal Pinjam: ${_fmtDate(String(od['startDate'] ?? ''))}'),
                        Text('Tanggal Kembali: ${_fmtDate(String(od['endDate'] ?? ''))}'),
                        const SizedBox(height: 6),
                        Text('Durasi: $days hari'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text('Details',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _detailRow(
                          left: 'Sewa × $days hari',
                          right: 'Rp.${formatPrice(subtotal)}',
                        ),
                        _detailRow(
                          left: 'Trip Fee',
                          right: 'Rp.${formatPrice(tripFee)}',
                        ),
                        const Divider(),
                        _detailRow(
                          left: 'Total',
                          right: 'Rp.${formatPrice(total)}',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text('Metode Pembayaran',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),

                  GestureDetector(
                    onTap: _openMethodPicker,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Text(
                            _selectedMethodCode ?? 'Pilih Metode Pembayaran',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          Icon(
                            _selectedMethodCode == null
                                ? Icons.chevron_right
                                : Icons.radio_button_checked,
                            color: _selectedMethodCode == null ? Colors.grey : Colors.red,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_selectedMethodCode == null) ? null : _confirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    disabledBackgroundColor: Colors.grey,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'Bayar Rp.${formatPrice(total)}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow({
    required String left,
    required String right,
    bool isBold = false,
  }) {
    final style = TextStyle(
      fontSize: 13,
      fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(left, style: style),
          Text(right, style: style),
        ],
      ),
    );
  }
}
