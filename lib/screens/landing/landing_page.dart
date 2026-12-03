
import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  void _goToAuth(BuildContext context) {
    Navigator.pushNamed(context, '/auth');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 750;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildNavbar(context, isMobile),
            _buildHero(context, isMobile),
            _buildFeatures(isMobile),
            _buildAbout(isMobile),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildNavbar(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 22 : 70,
        vertical: 22,
      ),
      color: Colors.white,
      child: Row(
        children: [
          const Text(
            'ORELLA',
            style: TextStyle(
              color: AppTheme.darkPink,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
          const Spacer(),
          if (!isMobile) ...[
            TextButton(
              onPressed: () {},
              child: const Text(
                'Home',
                style: TextStyle(color: AppTheme.darkText),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'About',
                style: TextStyle(color: AppTheme.darkText),
              ),
            ),
            const SizedBox(width: 18),
          ],
          OutlinedButton(
            onPressed: () => _goToAuth(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.darkPink,
              side: const BorderSide(color: AppTheme.darkPink),
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 15,
              ),
            ),
            child: const Text('Login'),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () => _goToAuth(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.darkPink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 15,
              ),
            ),
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context, bool isMobile) {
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
                _heroText(context, true),
                const SizedBox(height: 40),
                _heroDecoration(),
              ],
            )
          : Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _heroText(context, false),
                ),
                const SizedBox(width: 45),
                Expanded(
                  flex: 2,
                  child: _heroDecoration(),
                ),
              ],
            ),
    );
  }

  Widget _heroText(BuildContext context, bool isMobile) {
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
        const SizedBox(height: 22),
        Text(
          'Handmade with Love,\nMade for You.',
          style: TextStyle(
            color: AppTheme.darkText,
            fontSize: isMobile ? 37 : 53,
            height: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Temukan aksesoris handmade yang dibuat '
          'dengan penuh cinta untuk melengkapi setiap '
          'momen spesialmu.',
          style: TextStyle(
            color: Color(0xFF806B74),
            fontSize: 14,
            height: 1.9,
          ),
        ),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: () => _goToAuth(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.darkPink,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 30,
              vertical: 19,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Mulai Sekarang'),
              SizedBox(width: 10),
              Icon(Icons.arrow_forward, size: 17),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroDecoration() {
    return Container(
      height: 330,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5C7D7),
        borderRadius: BorderRadius.circular(180),
      ),
      child: const Center(
        child: Icon(
          Icons.auto_awesome,
          size: 115,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildFeatures(bool isMobile) {
    final features = [
      {
        'icon': Icons.favorite_border,
        'title': 'Made with Love',
        'description': 'Setiap produk dibuat dengan perhatian.',
      },
      {
        'icon': Icons.diamond_outlined,
        'title': 'Unique Design',
        'description': 'Desain cantik untuk melengkapi gayamu.',
      },
      {
        'icon': Icons.card_giftcard_outlined,
        'title': 'Perfect Gift',
        'description': 'Pilihan hadiah manis untuk orang spesial.',
      },
    ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 22 : 70,
        vertical: 65,
      ),
      child: Column(
        children: [
          const Text(
            'Why Choose ORELLA?',
            style: TextStyle(
              color: AppTheme.darkText,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 35),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: features.map((feature) {
              return Container(
                width: isMobile ? double.infinity : 280,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      feature['icon'] as IconData,
                      size: 38,
                      color: AppTheme.darkPink,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      feature['title'] as String,
                      style: const TextStyle(
                        color: AppTheme.darkText,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      feature['description'] as String,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF806B74),
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAbout(bool isMobile) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF3F7),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 25 : 100,
        vertical: 65,
      ),
      child: Column(
        children: [
          const Text(
            'A Little Something Special',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.darkText,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'ORELLA hadir untuk kamu yang menyukai '
            'detail kecil dan sentuhan personal. '
            'Kami percaya bahwa aksesoris sederhana '
            'bisa membuat setiap penampilan terasa lebih istimewa.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF806B74),
              fontSize: 14,
              height: 1.9,
            ),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.darkPink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 17,
              ),
            ),
            child: const Text('Discover ORELLA'),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 38,
      ),
      color: const Color(0xFF49343D),
      child: const Column(
        children: [
          Text(
            'ORELLA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.bold,
              letterSpacing: 5,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Handmade with Love, Made for You.',
            style: TextStyle(
              color: Color(0xFFF5CFDC),
              fontSize: 13,
            ),
          ),
          SizedBox(height: 25),
          Divider(color: Colors.white24),
          SizedBox(height: 12),
          Text(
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
