
import 'package:flutter/material.dart';

import 'config/app_theme.dart';
import 'services/auth_service.dart';

import 'screens/landing/landing_page.dart';
import 'screens/auth/auth_page.dart';
import 'screens/home/home_page.dart';
import 'screens/profile/profile_page.dart';
import 'screens/cart/cart_page.dart';
import 'screens/orders/checkout_page.dart';
import 'screens/orders/order_history_page.dart';
import 'screens/orders/order_detail_page.dart';
import 'screens/admin/admin_dashboard_page.dart';
import 'screens/admin/admin_orders_page.dart';
import 'screens/admin/admin_products_page.dart';
import 'screens/admin/admin_categories_page.dart';
import 'screens/admin/admin_customers_page.dart';

void main() {
  runApp(const OrellaApp());
}

class OrellaApp extends StatelessWidget {
  const OrellaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ORELLA - Handmade Accessories',
      theme: AppTheme.theme,
      home: const AuthGate(),
      routes: {
        '/landing': (context) => const LandingPage(),
        '/auth': (context) => const AuthPage(),
        '/home': (context) => const HomePage(),
        '/admin-dashboard': (context) => const AdminDashboardPage(),
        '/profile': (context) => const ProfilePage(),
        '/cart': (context) => const CartPage(),
        '/checkout': (context) => const CheckoutPage(),
        '/orders': (context) => const OrderHistoryPage(),
        '/order-detail': (context) => const OrderDetailPage(),
        '/admin-orders': (context) => const AdminOrdersPage(),
        '/admin-products': (context) => const AdminProductsPage(),
        '/admin-categories': (context) => const AdminCategoriesPage(),
        '/admin-customers': (context) => const AdminCustomersPage(),
        
        
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<Widget> pageFuture;

  @override
  void initState() {
    super.initState();
    pageFuture = _checkAuthentication();
  }

  Future<Widget> _checkAuthentication() async {
    try {
      final token = await AuthService.getToken();

      if (token == null || token.isEmpty) {
        return const LandingPage();
      }

      final user = await AuthService.getUser();
      final role = user?['role']?.toString().toLowerCase();

      if (role == 'admin') {
        return const AdminDashboardPage();
      }

      if (role == 'customer') {
        return const HomePage();
      }

      return const LandingPage();
    } catch (error) {
      return const LandingPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: pageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          return snapshot.data!;
        }

        return const LandingPage();
      },
    );
  }
}