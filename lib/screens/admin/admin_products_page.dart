
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/product_service.dart';
import '../../services/category_service.dart';
import '../../services/auth_service.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  List<dynamic> products = [];
  List<dynamic> categories = [];

  bool isLoading = true;
  String searchQuery = '';

  static const Color pink = Color(0xFFE88BAE);
  static const Color dark = Color(0xFF29232B);
  static const Color background = Color(0xFFF9F5F7);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final results = await Future.wait([
        ProductService.getProducts(),
        CategoryService.getCategories(),
      ]);

      if (!mounted) return;

      setState(() {
        products = results[0];
        categories = results[1];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  List<dynamic> get filteredProducts {
    return products.where((product) {
      final name = (product['name'] ?? '').toString().toLowerCase();
      return name.contains(searchQuery.toLowerCase());
    }).toList();
  }

  String rupiah(dynamic value) {
    final number = num.tryParse(value.toString()) ?? 0;
    return 'Rp ${number.toStringAsFixed(0)}';
  }

  Future<void> showProductForm({
    Map<String, dynamic>? product,
  }) async {
    final isEdit = product != null;

    final nameController = TextEditingController(
      text: product?['name']?.toString() ?? '',
    );

    final descriptionController = TextEditingController(
      text: product?['description']?.toString() ?? '',
    );

    final priceController = TextEditingController(
      text: product?['price']?.toString() ?? '',
    );

    final stockController = TextEditingController(
      text: product?['stock']?.toString() ?? '0',
    );

    String? selectedCategory =
        product?['category_id']?.toString();

    bool customizable =
        product?['is_customizable'] == true ||
        product?['is_customizable'] == 1 ||
        product?['is_customizable']?.toString() == '1';

    XFile? selectedImage;
    bool saving = false;

    if (selectedCategory != null &&
        !categories.any(
          (c) => c['id'].toString() == selectedCategory,
        )) {
      selectedCategory = null;
    }

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              Future<void> pickImage() async {
                try {
                  final picker = ImagePicker();

                  final image = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );

                  if (image == null) return;

                  final extension =
                      image.name.split('.').last.toLowerCase();

                  if (!['jpg', 'jpeg', 'png'].contains(extension)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Format foto harus JPG, JPEG, atau PNG',
                        ),
                      ),
                    );
                    return;
                  }

                  final bytes = await image.readAsBytes();

                  if (bytes.isEmpty) {
                    throw Exception(
                      'File foto kosong atau gagal dibaca',
                    );
                  }

                  setDialogState(() {
                    selectedImage = image;
                  });
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal memilih foto: $e'),
                    ),
                  );
                }
              }

              Future<void> save() async {
                if (nameController.text.trim().isEmpty ||
                    priceController.text.trim().isEmpty ||
                    selectedCategory == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Nama, kategori, dan harga wajib diisi',
                      ),
                    ),
                  );
                  return;
                }

                final price =
                    num.tryParse(priceController.text.trim());

                final stock =
                    int.tryParse(stockController.text.trim());

                if (price == null || price < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Harga tidak valid'),
                    ),
                  );
                  return;
                }

                if (stock == null || stock < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Stok tidak valid'),
                    ),
                  );
                  return;
                }

                setDialogState(() => saving = true);

                try {
                  if (isEdit) {
                    await ProductService.updateProduct(
                      id: int.parse(product['id'].toString()),
                      categoryId: selectedCategory!,
                      name: nameController.text.trim(),
                      description:
                          descriptionController.text.trim(),
                      price: price.toString(),
                      stock: stock.toString(),
                      isCustomizable: customizable,
                      image: selectedImage,
                    );
                  } else {
                    await ProductService.createProduct(
                      categoryId: selectedCategory!,
                      name: nameController.text.trim(),
                      description:
                          descriptionController.text.trim(),
                      price: price.toString(),
                      stock: stock.toString(),
                      isCustomizable: customizable,
                      image: selectedImage,
                    );
                  }

                  if (!mounted) return;

                  Navigator.pop(dialogContext);

                  await loadData();

                  if (!mounted) return;

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEdit
                            ? 'Produk berhasil diperbarui'
                            : 'Produk berhasil ditambahkan',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  setDialogState(() => saving = false);

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menyimpan produk: $e'),
                    ),
                  );
                }
              }

              return Dialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 480,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isEdit ? 'Edit Produk' : 'Tambah Produk',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: dark,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          isEdit
                              ? 'Perbarui informasi produk ORELLA'
                              : 'Masukkan informasi produk handmade baru',
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 22),

                        const Text(
                          'Foto Produk',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 10),

                        InkWell(
                          onTap: saving ? null : pickImage,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: background,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.black12,
                              ),
                            ),
                            child: selectedImage != null
                                ? ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                    child: FutureBuilder(
                                      future:
                                          selectedImage!.readAsBytes(),
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const Center(
                                            child:
                                                CircularProgressIndicator(
                                              color: pink,
                                            ),
                                          );
                                        }

                                        if (snapshot.hasError ||
                                            !snapshot.hasData) {
                                          return const Center(
                                            child: Icon(
                                              Icons.broken_image,
                                              size: 40,
                                              color: pink,
                                            ),
                                          );
                                        }

                                        return Image.memory(
                                          snapshot.data!,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                        );
                                      },
                                    ),
                                  )
                                : (product?['image_url'] != null &&
                                        product!['image_url']
                                            .toString()
                                            .isNotEmpty)
                                    ? ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                        child: Image.network(
                                          product['image_url'],
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          errorBuilder:
                                              (_, __, ___) =>
                                                  const Icon(
                                            Icons
                                                .add_photo_alternate_outlined,
                                            size: 40,
                                            color: pink,
                                          ),
                                        ),
                                      )
                                    : const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons
                                                .add_photo_alternate_outlined,
                                            size: 38,
                                            color: pink,
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'Pilih foto produk',
                                          ),
                                          SizedBox(height: 4),
                                          Text(
                                            'JPG, JPEG, atau PNG',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        _field(
                          nameController,
                          'Nama Produk',
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: selectedCategory,
                          decoration: _decoration('Kategori'),
                          isExpanded: true,
                          items: categories.map((category) {
                            return DropdownMenuItem<String>(
                              value: category['id'].toString(),
                              child: Text(
                                category['name'].toString(),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              selectedCategory = value;
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        _field(
                          descriptionController,
                          'Deskripsi Produk',
                          maxLines: 3,
                        ),

                        const SizedBox(height: 12),

                        _field(
                          priceController,
                          'Harga',
                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 12),

                        _field(
                          stockController,
                          'Stok',
                          keyboardType: TextInputType.number,
                        ),

                        const SizedBox(height: 8),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: pink,
                          title: const Text(
                            'Produk bisa custom',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          value: customizable,
                          onChanged: saving
                              ? null
                              : (value) {
                                  setDialogState(() {
                                    customizable = value;
                                  });
                                },
                        ),

                        const SizedBox(height: 20),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: saving
                                    ? null
                                    : () => Navigator.pop(
                                          dialogContext,
                                        ),
                                child: const Text('Batal'),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: ElevatedButton(
                                onPressed: saving ? null : save,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: pink,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                child: saving
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isEdit ? 'Simpan' : 'Tambah',
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      descriptionController.dispose();
      priceController.dispose();
      stockController.dispose();
    }
  }

  Future<void> confirmDelete(
    Map<String, dynamic> product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Produk?'),
        content: Text(
          'Yakin ingin menghapus "${product['name']}" dari daftar produk?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ProductService.deleteProduct(
        int.parse(product['id'].toString()),
      );

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  static InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  static Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: _decoration(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;

          return Row(
            children: [
              if (isWide)
                Container(
                  width: 230,
                  color: dark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: _buildSidebar(),
                ),

              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 76,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                      ),
                      color: Colors.white,
                      child: LayoutBuilder(
                        builder: (context, headerConstraints) {
                          final headerWide =
                              headerConstraints.maxWidth > 350;

                          return Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Manajemen Produk',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize:
                                        headerWide ? 22 : 17,
                                    fontWeight: FontWeight.bold,
                                    color: dark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.storefront_outlined,
                                color: pink,
                                size: 20,
                              ),
                              if (headerWide) ...[
                                const SizedBox(width: 8),
                                const Flexible(
                                  child: Text(
                                    'ORELLA Admin',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),

                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: loadData,
                        child: SingleChildScrollView(
                          physics:
                              const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(30),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Daftar Produk',
                                          style: TextStyle(
                                            fontSize: 25,
                                            fontWeight:
                                                FontWeight.bold,
                                            color: dark,
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          'Kelola produk handmade ORELLA',
                                          style: TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  ElevatedButton.icon(
                                    onPressed: categories.isEmpty
                                        ? null
                                        : () => showProductForm(),
                                    icon: const Icon(Icons.add),
                                    label: const Text(
                                      'Tambah Produk',
                                    ),
                                    style:
                                        ElevatedButton.styleFrom(
                                      backgroundColor: pink,
                                      foregroundColor:
                                          Colors.white,
                                      padding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 25),

                              TextField(
                                onChanged: (value) {
                                  setState(() {
                                    searchQuery = value;
                                  });
                                },
                                decoration: InputDecoration(
                                  hintText: 'Cari nama produk...',
                                  prefixIcon:
                                      const Icon(Icons.search),
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 22),

                              if (categories.isEmpty && !isLoading)
                                const Padding(
                                  padding:
                                      EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    'Belum ada kategori. Tambahkan kategori terlebih dahulu.',
                                    style: TextStyle(
                                      color: Colors.red,
                                    ),
                                  ),
                                ),

                              if (isLoading)
                                const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(50),
                                    child:
                                        CircularProgressIndicator(
                                      color: pink,
                                    ),
                                  ),
                                )
                              else if (filteredProducts.isEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(45),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                  child: const Column(
                                    children: [
                                      Icon(
                                        Icons.inventory_2_outlined,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'Produk belum tersedia',
                                        style: TextStyle(
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'Tambahkan produk pertama ORELLA.',
                                        style: TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, gridConstraints) {
                                    final width =
                                        gridConstraints.maxWidth;

                                    final columns = width >= 1100
                                        ? 3
                                        : width >= 650
                                            ? 2
                                            : 1;

                                    return GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount:
                                          filteredProducts.length,
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        crossAxisSpacing: 18,
                                        mainAxisSpacing: 18,
                                        mainAxisExtent: 330,
                                      ),
                                      itemBuilder: (context, index) {
                                        final item =
                                            Map<String, dynamic>.from(
                                          filteredProducts[index],
                                        );

                                        return _productCard(item);
                                      },
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSidebar() {
    return Column(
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

        const Text(
          'ADMIN PANEL',
          style: TextStyle(
            color: pink,
            fontSize: 10,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 45),

        _sidebarItem(
          Icons.dashboard_outlined,
          'Dashboard',
          false,
          () => Navigator.pushReplacementNamed(
            context,
            '/admin-dashboard',
          ),
        ),

        _sidebarItem(
          Icons.receipt_long_outlined,
          'Pesanan',
          false,
          () => Navigator.pushReplacementNamed(
            context,
            '/admin-orders',
          ),
        ),

        _sidebarItem(
          Icons.inventory_2_outlined,
          'Produk',
          true,
          () {},
        ),

        _sidebarItem(
          Icons.category_outlined,
          'Kategori',
          false,
          () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Manajemen kategori belum dibuat',
              ),
            ),
          ),
        ),

        const Spacer(),

        _sidebarItem(
          Icons.logout,
          'Logout',
          false,
          () async {
            await AuthService.logout();

            if (!context.mounted) return;

            Navigator.pushNamedAndRemoveUntil(
              context,
              '/landing',
              (route) => false,
            );
          },
        ),
      ],
    );
  }

  Widget _sidebarItem(
    IconData icon,
    String title,
    bool active,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: active
                ? pink.withValues(alpha: 0.18)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: active ? pink : Colors.white70,
                size: 20,
              ),

              const SizedBox(width: 12),

              Text(
                title,
                style: TextStyle(
                  color: active ? pink : Colors.white70,
                  fontWeight: active
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productCard(
    Map<String, dynamic> product,
  ) {
    final imageUrl =
        product['image_url']?.toString() ?? '';

    final stock =
        int.tryParse(product['stock']?.toString() ?? '0') ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 155,
            width: double.infinity,
            child: imageUrl.isEmpty
                ? Container(
                    color: background,
                    child: const Icon(
                      Icons.image_outlined,
                      size: 45,
                      color: pink,
                    ),
                  )
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: background,
                        child: const Icon(
                          Icons.broken_image_outlined,
                          size: 40,
                        ),
                      );
                    },
                  ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['category_name']?.toString() ??
                        'Tanpa kategori',
                    style: const TextStyle(
                      color: pink,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    product['name']?.toString() ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    rupiah(product['price']),
                    style: const TextStyle(
                      color: pink,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Stok: $stock',
                    style: TextStyle(
                      color: stock > 0
                          ? Colors.grey
                          : Colors.red,
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            showProductForm(product: product);
                          },
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 16,
                          ),
                          label: const Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: dark,
                            padding:
                                const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      IconButton(
                        tooltip: 'Hapus produk',
                        onPressed: () {
                          confirmDelete(product);
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
