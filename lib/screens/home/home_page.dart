
import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../services/product_service.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../../widgets/favorite_button.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<dynamic>> productsFuture;

  final cart = CartService.instance;

  @override
  void initState() {
    super.initState();
    productsFuture = ProductService.getProducts();
    cart.addListener(_updateCart);

    cekRole();
  }

  Future<void> cekRole() async {
    print('========== CEK ROLE USER ==========');

    try {
      final user = await AuthService.getUser();

      print('DATA USER: $user');
      print('ROLE USER: ${user?['role']}');
    } catch (error) {
      print('GAGAL MENGAMBIL USER: $error');
    }

    print('========== SELESAI ==========');
  }

  @override
  void dispose() {
    cart.removeListener(_updateCart);
    super.dispose();
  }

  void _updateCart() {
    if (mounted) setState(() {});
  }

  final List<Map<String, dynamic>> categories = [
    {'name': 'Bracelets', 'icon': Icons.favorite_border},
    {'name': 'Necklaces', 'icon': Icons.diamond_outlined},
    {'name': 'Rings', 'icon': Icons.circle_outlined},
    {'name': 'Earrings', 'icon': Icons.auto_awesome_outlined},
  ];

  Future<void> _openAccount() async {
    final token = await AuthService.getToken();

    if (!mounted) return;

    if (token != null) {
      await Navigator.pushNamed(context, '/profile');
    } else {
      await Navigator.pushNamed(context, '/auth');
    }
  }

  void _openCart() {
    Navigator.pushNamed(context, '/cart');
  }

  void _openOrders() {
    Navigator.pushNamed(context, '/orders');
  }

  void _addToCart(Map<String, dynamic> product) {
    cart.addToCart(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${product['name'] ?? 'Produk'} berhasil ditambahkan ke keranjang',
        ),
        backgroundColor: AppTheme.darkPink,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildNavbar(isMobile),
            _buildHero(isMobile),
            _buildCategories(isMobile),
            _buildProducts(isMobile),
            _buildFooter(isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildNavbar(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 65,
        vertical: 20,
      ),
      color: Colors.white,
      child: Row(
        children: [
          const Text(
            'ORELLA',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
              color: AppTheme.darkPink,
            ),
          ),
          const Spacer(),
          if (!isMobile) ...[
            _navItem('Home'),
            _navItem('Shop'),
            _navItem('About'),
            const SizedBox(width: 25),
            _ordersButton(),
            const SizedBox(width: 5),
            _cartButton(),
            const SizedBox(width: 10),
            _iconButton(
              Icons.person_outline,
              onPressed: _openAccount,
            ),
          ] else ...[
            _ordersButton(),
            _cartButton(),
            _iconButton(
              Icons.person_outline,
              onPressed: _openAccount,
            ),
            _iconButton(Icons.menu),
          ],
        ],
      ),
    );
  }

  Widget _ordersButton() {
    return IconButton(
      onPressed: _openOrders,
      tooltip: 'Riwayat Pesanan',
      icon: const Icon(
        Icons.receipt_long_outlined,
        color: AppTheme.darkPink,
      ),
    );
  }

  Widget _cartButton() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: _openCart,
          icon: const Icon(
            Icons.shopping_bag_outlined,
            color: AppTheme.darkText,
          ),
        ),
        if (cart.totalItems > 0)
          Positioned(
            right: 2,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: AppTheme.darkPink,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${cart.totalItems}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _navItem(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: TextButton(
        onPressed: () {},
        child: Text(
          title,
          style: const TextStyle(
            color: AppTheme.darkText,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _iconButton(
    IconData icon, {
    VoidCallback? onPressed,
  }) {
    return IconButton(
      onPressed: onPressed ?? () {},
      icon: Icon(
        icon,
        color: AppTheme.darkText,
      ),
    );
  }

  Widget _buildHero(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 25 : 75,
        vertical: isMobile ? 55 : 85,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFFE8F0),
            Color(0xFFFFF5F8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heroText(isMobile),
                const SizedBox(height: 35),
                _heroDecoration(),
              ],
            )
          : Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _heroText(isMobile),
                ),
                const SizedBox(width: 35),
                Expanded(
                  flex: 2,
                  child: _heroDecoration(),
                ),
              ],
            ),
    );
  }

  Widget _heroText(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HANDMADE ACCESSORIES',
          style: TextStyle(
            color: AppTheme.darkPink,
            letterSpacing: 3,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Handmade with Love,\nMade for You.',
          style: TextStyle(
            color: AppTheme.darkText,
            fontSize: isMobile ? 34 : 49,
            height: 1.25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Temukan aksesoris handmade yang dibuat '
          'dengan penuh cinta untuk melengkapi setiap momen spesialmu.',
          style: TextStyle(
            color: Color(0xFF806B74),
            fontSize: 14,
            height: 1.8,
          ),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.darkPink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 19,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Explore Collection'),
        ),
      ],
    );
  }

  Widget _heroDecoration() {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5C7D7),
        borderRadius: BorderRadius.circular(150),
      ),
      child: const Center(
        child: Icon(
          Icons.auto_awesome,
          size: 100,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCategories(bool isMobile) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 65,
        vertical: 55,
      ),
      child: Column(
        children: [
          _sectionTitle(
            'Shop by Category',
            'Find your favorite pieces',
          ),
          const SizedBox(height: 30),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 2 : 4,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: isMobile ? 1.35 : 1.7,
            ),
            itemBuilder: (context, index) {
              final category = categories[index];

              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEFF4),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      category['icon'],
                      color: AppTheme.darkPink,
                      size: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      category['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkText,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProducts(bool isMobile) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF3F7),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 65,
        vertical: 55,
      ),
      child: Column(
        children: [
          _sectionTitle(
            'Our Best Sellers',
            'Handpicked accessories just for you',
          ),
          const SizedBox(height: 30),
          FutureBuilder<List<dynamic>>(
            future: productsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(
                    color: AppTheme.darkPink,
                  ),
                );
              }

              if (snapshot.hasError) {
                return Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 45,
                      color: AppTheme.darkPink,
                    ),
                    const SizedBox(height: 12),
                    const Text('Produk belum bisa dimuat.'),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          productsFuture = ProductService.getProducts();
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                );
              }

              final products = snapshot.data ?? [];

              if (products.isEmpty) {
                return const Text('Belum ada produk tersedia.');
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length > 4 ? 4 : products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 2 : 4,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 20,
                  childAspectRatio: isMobile ? 0.62 : 0.72,
                ),
                itemBuilder: (context, index) {
                  return _productCard(
                    Map<String, dynamic>.from(products[index]),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> product) {
    final imageUrl = product['image_url']?.toString() ?? '';

    final price = double.tryParse(
          product['price']?.toString() ?? '0',
        ) ??
        0;

    final productId = int.parse(product['id'].toString());

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: const Color(0xFFFFEAF1),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.image_outlined,
                              size: 45,
                              color: AppTheme.darkPink,
                            );
                          },
                        )
                      : const Icon(
                          Icons.favorite_border,
                          size: 50,
                          color: AppTheme.darkPink,
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: FavoriteButton(
                      productId: productId,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name']?.toString() ?? 'Product',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.darkText,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Rp ${price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: AppTheme.darkPink,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 9),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () => _addToCart(product),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.darkPink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Tambah ke Keranjang',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppTheme.darkText,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF947D86),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 40,
      ),
      color: const Color(0xFF49343D),
      child: Column(
        children: [
          const Text(
            'ORELLA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 5,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Handmade with Love, Made for You.',
            style: TextStyle(
              color: Color(0xFFF5CFDC),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 25),
          const Divider(color: Colors.white24),
          const SizedBox(height: 15),
          const Text(
            '© 2026 ORELLA. All Rights Reserved.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
