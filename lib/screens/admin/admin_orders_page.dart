
import 'package:flutter/material.dart';

import '../../services/order_service.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  late Future<List<dynamic>> _ordersFuture;

  static const Color dark = Color(0xFF25212A);
  static const Color pink = Color(0xFFD96C91);
  static const Color background = Color(0xFFF8F6F7);
  static const Color muted = Color(0xFF89838B);

  final List<String> statuses = [
    'pending',
    'processing',
    'shipped',
    'completed',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    _ordersFuture = OrderService.getAllOrders();
  }

  Future<void> _refresh() async {
    setState(_loadOrders);
    await _ordersFuture;
  }

  String _currency(dynamic value) {
    final amount = num.tryParse(value?.toString() ?? '') ?? 0;
    final formatted = amount.toStringAsFixed(0);

    return 'Rp ${formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  String _date(dynamic value) {
    if (value == null) return '-';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return value.toString();

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Menunggu';
      case 'processing':
        return 'Diproses';
      case 'shipped':
        return 'Dikirim';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.deepPurple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return muted;
    }
  }

  bool _isFinalStatus(String status) {
    return status == 'completed' || status == 'cancelled';
  }

  Future<void> _showOrderDetail(dynamic order) async {
    final id = int.tryParse(
      (order['id'] ?? order['order_id']).toString(),
    );

    if (id == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: FutureBuilder<Map<String, dynamic>>(
                future: OrderService.getOrderById(id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const SizedBox(
                      height: 180,
                      child: Center(
                        child: CircularProgressIndicator(color: pink),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Gagal mengambil detail pesanan'),
                        const SizedBox(height: 12),
                        Text(snapshot.error.toString()),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('Tutup'),
                        ),
                      ],
                    );
                  }

                  final data = snapshot.data ?? {};
                  final items = data['items'] is List
                      ? List<dynamic>.from(data['items'])
                      : <dynamic>[];

                  final status =
                      data['status']?.toString() ?? 'pending';

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Detail Pesanan',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: dark,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                        const Divider(),
                        _detailRow(
                          'Kode Pesanan',
                          data['order_code']?.toString() ?? '#$id',
                        ),
                        _detailRow(
                          'Pelanggan',
                          data['customer_name']?.toString() ?? '-',
                        ),
                        _detailRow(
                          'Email',
                          data['customer_email']?.toString() ?? '-',
                        ),
                        _detailRow(
                          'Tanggal',
                          _date(data['created_at']),
                        ),
                        _detailRow(
                          'Alamat Pengiriman',
                          data['shipping_address']?.toString() ?? '-',
                        ),
                        _detailRow(
                          'Pembayaran',
                          data['payment_status']?.toString() ?? '-',
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Produk yang Dibeli',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (items.isEmpty)
                          const Text('Tidak ada detail produk')
                        else
                          ...items.map((item) {
                            if (item is! Map) {
                              return const SizedBox.shrink();
                            }

                            final name =
                                item['product_name'] ?? 'Produk';
                            final quantity = item['quantity'] ?? 0;
                            final subtotal = item['subtotal'] ??
                                ((num.tryParse(
                                          item['price']?.toString() ?? '',
                                        ) ??
                                        0) *
                                    (num.tryParse(
                                          quantity.toString(),
                                        ) ??
                                        0));

                            return Container(
                              margin: const EdgeInsets.only(bottom: 9),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: background,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name.toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: dark,
                                          ),
                                        ),
                                        Text(
                                          'Jumlah: $quantity',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    _currency(subtotal),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: dark,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        const Divider(height: 25),
                        _detailRow(
                          'Total Pembayaran',
                          _currency(data['total_price']),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text(
                              'Status: ',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: dark,
                              ),
                            ),
                            _statusBadge(status),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext),
                            child: const Text('Tutup'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              title,
              style: const TextStyle(
                color: muted,
                fontSize: 12,
              ),
            ),
          ),
          const Text(':  '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: dark,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _changeStatus(
    int orderId,
    String currentStatus,
  ) async {
    String selectedStatus = currentStatus;

    final newStatus = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ubah Status Pesanan'),
              content: DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status Pesanan',
                  border: OutlineInputBorder(),
                ),
                items: statuses.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(_statusLabel(status)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () =>
                      Navigator.pop(dialogContext, selectedStatus),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (newStatus == null || newStatus == currentStatus) return;

    try {
      await OrderService.updateOrderStatus(
        orderId: orderId,
        status: newStatus,
      );

      if (!mounted) return;

      setState(_loadOrders);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status pesanan berhasil diperbarui'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildOrderCard(dynamic order) {
    if (order is! Map) return const SizedBox.shrink();

    final id = int.tryParse(
      (order['id'] ?? order['order_id']).toString(),
    );

    final status = order['status']?.toString() ?? 'pending';
    final customer = order['customer_name'] ?? 'Pelanggan';
    final code = order['order_code'] ?? '#$id';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFF0EDF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: pink,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  code.toString(),
                  style: const TextStyle(
                    color: dark,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              _statusBadge(status),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            customer.toString(),
            style: const TextStyle(
              color: dark,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            order['customer_email']?.toString() ?? '-',
            style: const TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: muted,
              ),
              const SizedBox(width: 6),
              Text(
                _date(order['created_at']),
                style: const TextStyle(color: muted, fontSize: 11),
              ),
              const Spacer(),
              Text(
                _currency(order['total_price']),
                style: const TextStyle(
                  color: dark,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const Divider(height: 25),
          Wrap(
            spacing: 9,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: id == null ? null : () => _showOrderDetail(order),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('Detail'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: pink,
                ),
              ),
              if (!_isFinalStatus(status))
                ElevatedButton.icon(
                  onPressed: id == null
                      ? null
                      : () => _changeStatus(id, status),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Ubah Status'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: dark,
        elevation: 0,
        title: const Text(
          'Manajemen Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: pink),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text('Gagal mengambil data pesanan'),
                    const SizedBox(height: 8),
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    color: muted,
                    size: 48,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada pesanan',
                    style: TextStyle(
                      color: dark,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: pink,
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Text(
                  '${orders.length} pesanan ditemukan',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 15),
                ...orders.map(_buildOrderCard),
              ],
            ),
          );
        },
      ),
    );
  }
}
