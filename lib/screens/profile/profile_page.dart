
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/order_service.dart';
import '../favorite/favorite_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? user;

  bool isLoading = true;
  bool isPickingImage = false;
  bool isSavingProfile = false;

  Uint8List? profileImage;
  String? profileImageUrl;
  int totalOrders = 0;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final userData = await AuthService.getProfileFromServer();

      int orderCount = 0;

      try {
        final orders = await OrderService.getMyOrders();
        orderCount = orders.length;
      } catch (_) {}

      if (!mounted) return;

      setState(() {
        user = userData;
        profileImageUrl = userData['profile_image']?.toString();
        totalOrders = orderCount;
        isLoading = false;
      });
    } catch (_) {
      final localUser = await AuthService.getUser();

      if (!mounted) return;

      setState(() {
        user = localUser;
        profileImageUrl = localUser?['profile_image']?.toString();
        isLoading = false;
      });
    }
  }

  // MEMBUKA HALAMAN FAVORITE
  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FavoritePage(),
      ),
    );
  }

  // MEMBUKA HALAMAN ORDER
  void openOrders() {
    Navigator.pushNamed(context, '/orders');
  }

  // UPLOAD FOTO PROFIL
  Future<void> pickProfileImage() async {
    if (isPickingImage) return;

    try {
      setState(() => isPickingImage = true);

      final picker = ImagePicker();

      final image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1000,
      );

      if (image == null) {
        if (mounted) setState(() => isPickingImage = false);
        return;
      }

      final bytes = await image.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('File gambar kosong');
      }

      final result = await AuthService.uploadProfileImage(
        imageBytes: bytes,
        fileName: image.name,
      );

      final imageUrl =
          result['data']['profile_image']?.toString();

      if (imageUrl == null || imageUrl.isEmpty) {
        throw Exception('URL foto tidak ditemukan');
      }

      if (!mounted) return;

      setState(() {
        profileImage = bytes;
        profileImageUrl = imageUrl;
        isPickingImage = false;
        user?['profile_image'] = imageUrl;
      });

      showMessage('Foto profil berhasil disimpan!');
    } catch (error) {
      if (!mounted) return;

      setState(() => isPickingImage = false);
      showMessage('Gagal mengupload foto: $error', isError: true);
    }
  }

  // EDIT PROFILE
  Future<void> showEditProfileDialog() async {
    final nameController = TextEditingController(
      text: user?['name']?.toString() ?? '',
    );

    final emailController = TextEditingController(
      text: user?['email']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      barrierDismissible: !isSavingProfile,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(
                'Edit Profile',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkText,
                ),
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama',
                        prefixIcon: const Icon(
                          Icons.person_outline,
                          color: AppTheme.darkPink,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(
                            color: AppTheme.darkPink,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: const Icon(
                          Icons.email_outlined,
                          color: AppTheme.darkPink,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: const BorderSide(
                            color: AppTheme.darkPink,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }

                        final emailRegex =
                            RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

                        if (!emailRegex.hasMatch(value.trim())) {
                          return 'Format email tidak valid';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSavingProfile
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: isSavingProfile
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {});
                          setState(() => isSavingProfile = true);

                          try {
                            final updatedUser =
                                await AuthService.updateProfile(
                              name: nameController.text.trim(),
                              email: emailController.text.trim(),
                            );

                            if (!mounted) return;

                            setState(() {
                              user = updatedUser;
                              isSavingProfile = false;
                            });

                            Navigator.pop(dialogContext);
                            showMessage('Profil berhasil diperbarui!');
                          } catch (error) {
                            if (!mounted) return;

                            setState(() => isSavingProfile = false);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  error.toString().replaceFirst(
                                    'Exception: ',
                                    '',
                                  ),
                                ),
                                backgroundColor: Colors.redAccent,
                              ),
                            );

                            setDialogState(() {});
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.darkPink,
                    foregroundColor: Colors.white,
                  ),
                  child: isSavingProfile
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    emailController.dispose();
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.redAccent : AppTheme.darkPink,
      ),
    );
  }

  // LOGOUT
  Future<void> handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun ORELLA?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.darkPink,
              foregroundColor: Colors.white,
            ),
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

  void showComingSoon(String feature) {
    showMessage('$feature akan segera tersedia.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: AppTheme.darkText,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppTheme.darkPink,
              ),
            )
          : user == null
              ? _buildNotLoggedIn()
              : _buildProfile(),
    );
  }

  Widget _buildNotLoggedIn() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.account_circle_outlined,
            size: 75,
            color: AppTheme.darkPink,
          ),
          const SizedBox(height: 15),
          const Text('Kamu belum login.'),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kembali'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    final name = user?['name']?.toString() ?? 'Customer';
    final email = user?['email']?.toString() ?? '-';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(name, email),
              const SizedBox(height: 25),
              _sectionTitle('Quick Access'),
              const SizedBox(height: 12),
              _buildQuickAccess(),
              const SizedBox(height: 25),
              _sectionTitle('Preferences'),
              const SizedBox(height: 12),
              _buildMenuGroup([
                _menuItem(
                  icon: Icons.location_on_outlined,
                  title: 'Delivery Address',
                  subtitle: 'Manage your delivery address',
                  onTap: () => showComingSoon('Delivery Address'),
                ),
                _menuItem(
                  icon: Icons.notifications_none,
                  title: 'Notifications',
                  subtitle: 'Manage your notifications',
                  onTap: () => showComingSoon('Notifications'),
                ),
                _menuItem(
                  icon: Icons.person_outline,
                  title: 'Account Information',
                  subtitle: 'Edit your name and email',
                  onTap: showAccountInfo,
                ),
              ]),
              const SizedBox(height: 25),
              _sectionTitle('Support'),
              const SizedBox(height: 12),
              _buildMenuGroup([
                _menuItem(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  subtitle: 'Get help and find answers',
                  onTap: () => showComingSoon('Help & Support'),
                ),
                _menuItem(
                  icon: Icons.info_outline,
                  title: 'About ORELLA',
                  subtitle: 'Learn more about us',
                  onTap: showAbout,
                ),
              ]),
              const SizedBox(height: 25),
              _buildLogoutButton(),
              const SizedBox(height: 25),
              Center(
                child: Text(
                  'Handmade with Love, Made for You.',
                  style: GoogleFonts.poppins(
                    color: Colors.grey,
                    fontSize: 11,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String name, String email) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFDCE8),
            Color(0xFFF6BFD2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPink.withOpacity(0.20),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: isPickingImage ? null : pickProfileImage,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),
                        color: Colors.white,
                      ),
                      child: ClipOval(
                        child: _buildProfileAvatar(),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: AppTheme.darkPink,
                          shape: BoxShape.circle,
                          border: Border.fromBorderSide(
                            BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                        child: isPickingImage
                            ? const Padding(
                                padding: EdgeInsets.all(7),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi, $name 👋',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.darkText,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      email,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppTheme.darkText.withOpacity(0.75),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: isPickingImage ? null : pickProfileImage,
                      child: Text(
                        isPickingImage
                            ? 'Uploading photo...'
                            : 'Change profile photo',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkPink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _buildStatistic(
                  icon: Icons.shopping_bag_outlined,
                  value: totalOrders.toString(),
                  label: 'Orders',
                  onTap: openOrders,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatistic(
                  icon: Icons.favorite_border,
                  value: '0',
                  label: 'Favorites',
                  onTap: openFavorites,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar() {
    if (profileImage != null) {
      return Image.memory(
        profileImage!,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
      );
    }

    if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      return Image.network(
        profileImageUrl!,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.person,
            size: 58,
            color: AppTheme.darkPink,
          );
        },
      );
    }

    return const Icon(
      Icons.person,
      size: 58,
      color: AppTheme.darkPink,
    );
  }

  Widget _buildStatistic({
    required IconData icon,
    required String value,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppTheme.lightPink,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppTheme.darkPink,
                size: 21,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkText,
                    ),
                  ),
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey[600],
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

  Widget _buildQuickAccess() {
    return Row(
      children: [
        Expanded(
          child: _quickCard(
            icon: Icons.shopping_bag_outlined,
            title: 'My Orders',
            subtitle: 'Track your recent orders',
            onTap: openOrders,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickCard(
            icon: Icons.favorite_border,
            title: 'Favorites',
            subtitle: 'View your saved products',
            onTap: openFavorites,
          ),
        ),
      ],
    );
  }

  Widget _quickCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(minHeight: 115),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppTheme.lightPink,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppTheme.darkPink,
                size: 20,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.darkPink,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 5),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppTheme.darkText,
        ),
      ),
    );
  }

  Widget _buildMenuGroup(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: AppTheme.lightPink,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppTheme.darkPink,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.darkPink,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton.icon(
        onPressed: handleLogout,
        icon: const Icon(Icons.logout),
        label: Text(
          'Log out',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppTheme.darkPink,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  // ACCOUNT INFORMATION
  void showAccountInfo() {
    final name = user?['name']?.toString() ?? '-';
    final email = user?['email']?.toString() ?? '-';
    final role = user?['role']?.toString() ?? 'customer';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Account Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: $name'),
            const SizedBox(height: 8),
            Text('Email: $email'),
            const SizedBox(height: 8),
            Text('Role: $role'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              showEditProfileDialog();
            },
            icon: const Icon(Icons.edit, size: 17),
            label: const Text('Edit Profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.darkPink,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ABOUT ORELLA
  void showAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About ORELLA'),
        content: const Text(
          'ORELLA is a handmade accessories brand. '
          'Handmade with Love, Made for You.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
