
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../services/order_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final Color dark = const Color(0xFF29212A);
  final Color pink = const Color(0xFFE88BAF);
  final Color background = const Color(0xFFF8F5F7);

  List<dynamic> orders = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await OrderService.getAllOrders();

      if (!mounted) return;

      setState(() {
        orders = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  int get totalOrders => orders.length;

  int get pendingOrders => orders.where((order) {
    return (order['status'] ?? '').toString().toLowerCase() == 'pending';
  }).length;

  int get processingOrders => orders.where((order) {
    return (order['status'] ?? '').toString().toLowerCase() == 'processing';
  }).length;

  int get completedOrders => orders.where((order) {
    return (order['status'] ?? '').toString().toLowerCase() == 'completed';
  }).length;

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun admin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE88BAF),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/landing',
      (route) => false,
    );
  }

  void navigateTo(String route) {
    Navigator.pushNamed(context, route);
  }

  Widget buildMenuItem({
    required IconData icon,
    required String title,
    required String route,
    bool selected = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (route != '/admin-dashboard') {
            navigateTo(route);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: selected ? pink : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : Colors.white70,
                size: 21,
              ),
              const SizedBox(width: 13),
              Text(
                title,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontWeight:
                      selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSidebar() {
    return Container(
      width: 250,
      color: dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 30, 20, 35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ORELLA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'ADMIN PANEL',
                  style: TextStyle(
                    color: pink,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 25, bottom: 12),
            child: Text(
              'MENU UTAMA',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),

          buildMenuItem(
            icon: Icons.dashboard_outlined,
            title: 'Dashboard',
            route: '/admin-dashboard',
            selected: true,
          ),
          buildMenuItem(
            icon: Icons.receipt_long_outlined,
            title: 'Pesanan',
            route: '/admin-orders',
          ),
          buildMenuItem(
            icon: Icons.shopping_bag_outlined,
            title: 'Produk',
            route: '/admin-products',
          ),
          buildMenuItem(
            icon: Icons.category_outlined,
            title: 'Kategori',
            route: '/admin-categories',
          ),
          buildMenuItem(
            icon: Icons.people_outline,
            title: 'Pelanggan',
            route: '/admin-customers',
          ),

          const Spacer(),

          Padding(
            padding: const EdgeInsets.all(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: logout,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 14,
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.logout,
                      color: Colors.white70,
                      size: 21,
                    ),
                    SizedBox(width: 13),
                    Text(
                      'Logout',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget buildStatCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(height: 18),
          Text(
            value.toString(),
            style: TextStyle(
              color: dark,
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRecentOrders() {
    final recentOrders = orders.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pesanan Terbaru',
                style: TextStyle(
                  color: dark,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => navigateTo('/admin-orders'),
                child: Text(
                  'Lihat Semua',
                  style: TextStyle(color: pink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (recentOrders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 25),
              child: Center(
                child: Text(
                  'Belum ada pesanan.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          else
            ...recentOrders.map((order) {
              final customerName =
                  order['customer_name'] ??
                  order['name'] ??
                  'Pelanggan';

              final status =
                  (order['status'] ?? 'pending').toString();

              final orderId = order['id'] ?? '-';

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade100,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: pink.withValues(alpha: 0.13),
                      child: Icon(
                        Icons.receipt_long,
                        color: pink,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customerName.toString(),
                            style: TextStyle(
                              color: dark,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pesanan #$orderId',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor(status).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: _statusColor(status),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'processing':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Widget buildDashboardContent() {
    return RefreshIndicator(
      color: pink,
      onRefresh: loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dashboard',
                        style: TextStyle(
                          color: dark,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Selamat datang di halaman admin ORELLA.',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: loadDashboard,
                  icon: Icon(Icons.refresh, color: pink),
                  tooltip: 'Refresh data',
                ),
              ],
            ),

            const SizedBox(height: 25),

            if (isLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: CircularProgressIndicator(color: pink),
                ),
              )
            else if (errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 35,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: loadDashboard,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth > 850
                          ? 4
                          : constraints.maxWidth > 500
                              ? 2
                              : 1;

                      final cards = [
                        buildStatCard(
                          title: 'Total Pesanan',
                          value: totalOrders,
                          icon: Icons.shopping_bag_outlined,
                          color: pink,
                        ),
                        buildStatCard(
                          title: 'Menunggu',
                          value: pendingOrders,
                          icon: Icons.access_time,
                          color: Colors.orange,
                        ),
                        buildStatCard(
                          title: 'Diproses',
                          value: processingOrders,
                          icon: Icons.local_shipping_outlined,
                          color: Colors.blue,
                        ),
                        buildStatCard(
                          title: 'Selesai',
                          value: completedOrders,
                          icon: Icons.check_circle_outline,
                          color: Colors.green,
                        ),
                      ];

                      return GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: columns == 1 ? 2.5 : 1.45,
                        children: cards,
                      );
                    },
                  ),

                  const SizedBox(height: 25),
                  buildRecentOrders(),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 750) {
            return Row(
              children: [
                buildSidebar(),
                Expanded(child: buildDashboardContent()),
              ],
            );
          }

          return Scaffold(
            backgroundColor: background,
            appBar: AppBar(
              backgroundColor: dark,
              foregroundColor: Colors.white,
              title: const Text(
                'ORELLA ADMIN',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            drawer: Drawer(
              backgroundColor: dark,
              child: buildSidebar(),
            ),
            body: buildDashboardContent(),
          );
        },
      ),
    );
  }
}
