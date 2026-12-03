
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/app_theme.dart';
import '../../services/order_service.dart';

class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late Future<Map<String, dynamic>> _orderFuture;

  int? orderId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (orderId == null) {
      final arguments = ModalRoute.of(context)?.settings.arguments;

      if (arguments is Map) {
        final order = Map<String, dynamic>.from(arguments);
        orderId = int.tryParse(order['id'].toString());
      } else if (arguments is int) {
        orderId = arguments;
      }

      if (orderId != null) {
        _loadOrder();
      }
    }
  }

  void _loadOrder() {
    _orderFuture = OrderService.getOrderById(orderId!);
  }

  Future<void> _refreshOrder() async {
    setState(() {
      _loadOrder();
    });

    await _orderFuture;
  }

  String formatRupiah(dynamic value) {
    final number =
        double.tryParse(value?.toString() ?? '0') ?? 0;

    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  String formatDate(dynamic value) {
    if (value == null) return '-';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      return DateFormat(
        'dd MMMM yyyy, HH:mm',
        'id_ID',
      ).format(date);
    } catch (_) {
      return value.toString();
    }
  }

  String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'processing':
        return 'Sedang Diproses';
      case 'shipped':
        return 'Sedang Dikirim';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'shipped':
        return Colors.blue;
      case 'processing':
        return Colors.orange;
      default:
        return AppTheme.darkPink;
    }
  }

  String paymentLabel(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return 'Sudah Dibayar';
      case 'unpaid':
        return 'Belum Dibayar';
      default:
        return status;
    }
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.darkText,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetail(Map<String, dynamic> order) {
    final status = order['status']?.toString() ?? 'pending';

    final orderCode =
        order['order_code']?.toString() ?? '-';

    final total = order['total_price'] ?? 0;

    final address =
        order['shipping_address']?.toString() ?? '-';

    final paymentStatus =
        order['payment_status']?.toString() ?? 'unpaid';

    final date = order['created_at'];

    final items = order['items'] is List
        ? List<dynamic>.from(order['items'])
        : <dynamic>[];

    final color = statusColor(status);

    return RefreshIndicator(
      color: AppTheme.primaryPink,
      onRefresh: _refreshOrder,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATUS PESANAN
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFF4),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Status Pesanan',
                    style: TextStyle(
                      color: AppTheme.darkText,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel(status),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // INFORMASI PESANAN
            const Text(
              'Informasi Pesanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkText,
              ),
            ),

            const SizedBox(height: 15),

            _infoRow('Kode Pesanan', orderCode),
            _infoRow('Tanggal Pesanan', formatDate(date)),
            _infoRow(
              'Pembayaran',
              paymentLabel(paymentStatus),
            ),

            const SizedBox(height: 25),

            // DAFTAR PRODUK
            const Text(
              'Produk yang Dipesan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkText,
              ),
            ),

            const SizedBox(height: 15),

            if (items.isNotEmpty)
              ...items.map((item) {
                final product = Map<String, dynamic>.from(item);

                final name = product['product_name'] ??
                    product['name'] ??
                    'Produk ORELLA';

                final quantity = product['quantity'] ?? 1;

                final price = product['price'] ?? 0;

                final subtotal = product['subtotal'] ??
                    ((double.tryParse(price.toString()) ?? 0) *
                        (int.tryParse(quantity.toString()) ?? 1));

                final image =
                    product['product_image']?.toString() ??
                    product['image_url']?.toString() ??
                    '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFF3DCE5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 65,
                        height: 65,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEFF4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: image.isNotEmpty
                            ? Image.network(
                                image,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(
                                  Icons.favorite_border,
                                  color: AppTheme.darkPink,
                                ),
                              )
                            : const Icon(
                                Icons.favorite_border,
                                color: AppTheme.darkPink,
                              ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkText,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              '${quantity}x ${formatRupiah(price)}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              formatRupiah(subtotal),
                              style: const TextStyle(
                                color: AppTheme.darkPink,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              })
            else
              const Text('Informasi produk tidak tersedia.'),

            const SizedBox(height: 25),

            // ALAMAT PENGIRIMAN
            const Text(
              'Alamat Pengiriman',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkText,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFF3DCE5),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppTheme.darkPink,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      address,
                      style: const TextStyle(
                        color: AppTheme.darkText,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // TOTAL PEMBAYARAN
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFF4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkText,
                    ),
                  ),
                  Text(
                    formatRupiah(total),
                    style: const TextStyle(
                      color: AppTheme.darkPink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (orderId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail Pesanan'),
        ),
        body: const Center(
          child: Text('ID pesanan tidak ditemukan.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text(
          'Detail Pesanan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkText,
          ),
        ),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _refreshOrder,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _orderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryPink,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 55,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Gagal mengambil detail pesanan',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _refreshOrder,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Data pesanan tidak ditemukan.'),
            );
          }

          return _buildOrderDetail(snapshot.data!);
        },
      ),
    );
  }
}