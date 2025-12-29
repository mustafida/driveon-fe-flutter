import 'package:flutter/material.dart';

class PaymentChannel {
  final String code; // contoh: QRIS2, OVO
  final String name; // contoh: QRIS, OVO
  final String group; // contoh: E-Wallet
  final bool active;

  PaymentChannel({
    required this.code,
    required this.name,
    required this.group,
    required this.active,
  });

  factory PaymentChannel.fromJson(Map<String, dynamic> j) {
    return PaymentChannel(
      code: String(j['code'] ?? ''),
      name: String(j['name'] ?? ''),
      group: String(j['group'] ?? ''),
      active: (j['active'] == true),
    );
  }
}

class PaymentMethodScreen extends StatefulWidget {
  final String? initialCode;
  final List<PaymentChannel> channels;

  const PaymentMethodScreen({
    super.key,
    required this.channels,
    this.initialCode,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  static const primaryBlue = Color(0xFF0066FF);
  String? _selectedCode;

  @override
  void initState() {
    super.initState();
    _selectedCode = widget.initialCode;
  }

  @override
  Widget build(BuildContext context) {
    final activeChannels = widget.channels.where((c) => c.active).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Metode Pembayaran',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: activeChannels.isEmpty
                ? const Center(child: Text('Channel pembayaran belum tersedia'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    itemCount: activeChannels.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final c = activeChannels[index];
                      final selected = _selectedCode == c.code;

                      return Material(
                        color: Colors.white,
                        elevation: 1,
                        borderRadius: BorderRadius.circular(18),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.grey.shade200,
                            child: Text(
                              c.name.isNotEmpty ? c.name[0] : '?',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          title: Text(
                            c.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${c.group} • ${c.code}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_unchecked,
                            color: selected ? Colors.red : Colors.grey,
                          ),
                          onTap: () => setState(() => _selectedCode = c.code),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedCode == null
                      ? null
                      : () => Navigator.pop(context, _selectedCode),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    disabledBackgroundColor: Colors.grey,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Pilih Metode Pembayaran',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
