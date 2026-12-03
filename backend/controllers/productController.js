const db = require('../config/db');
const cloudinary = require('../config/cloudinary');
const { Readable } = require('stream');

// Fungsi upload gambar ke Cloudinary
const uploadToCloudinary = (buffer) => {
    return new Promise((resolve, reject) => {
        const stream = cloudinary.uploader.upload_stream(
            {
                folder: 'orella/products',
                resource_type: 'image'
            },
            (error, result) => {
                if (error) return reject(error);
                resolve(result);
            }
        );

        Readable.from(buffer).pipe(stream);
    });
};

// GET: Menampilkan semua produk
const getProducts = async (req, res) => {
    try {
        const [products] = await db.query(`
            SELECT
                p.*,
                c.name AS category_name
            FROM products p
            LEFT JOIN categories c ON p.category_id = c.id
            ORDER BY p.id DESC
        `);

        res.status(200).json({
            success: true,
            message: 'Data produk berhasil diambil',
            data: products
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil data produk',
            error: error.message
        });
    }
};

// GET: Menampilkan detail produk
const getProductById = async (req, res) => {
    try {
        const { id } = req.params;

        const [products] = await db.query(`
            SELECT
                p.*,
                c.name AS category_name
            FROM products p
            LEFT JOIN categories c ON p.category_id = c.id
            WHERE p.id = ?
        `, [id]);

        if (products.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Produk tidak ditemukan'
            });
        }

        res.status(200).json({
            success: true,
            message: 'Detail produk berhasil diambil',
            data: products[0]
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil detail produk',
            error: error.message
        });
    }
};

// POST: Menambahkan produk
const createProduct = async (req, res) => {
    try {
        const {
            category_id,
            name,
            description,
            price,
            stock,
            is_customizable
        } = req.body;

        if (!category_id || !name || !name.trim() || price === undefined) {
            return res.status(400).json({
                success: false,
                message: 'Kategori, nama, dan harga wajib diisi'
            });
        }

        if (!Number.isFinite(Number(price)) || Number(price) < 0) {
            return res.status(400).json({
                success: false,
                message: 'Harga harus berupa angka dan tidak boleh negatif'
            });
        }

        const stockValue = stock === undefined ? 0 : Number(stock);

        if (!Number.isInteger(stockValue) || stockValue < 0) {
            return res.status(400).json({
                success: false,
                message: 'Stok harus berupa bilangan bulat dan tidak boleh negatif'
            });
        }

        const [categories] = await db.query(
            'SELECT id FROM categories WHERE id = ?',
            [category_id]
        );

        if (categories.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Kategori tidak ditemukan'
            });
        }

        let imageUrl = null;

        if (req.file) {
            const uploadedImage = await uploadToCloudinary(req.file.buffer);
            imageUrl = uploadedImage.secure_url;
        }

        const customizable =
            is_customizable === true ||
            is_customizable === 'true' ||
            is_customizable === '1' ? 1 : 0;

        const [result] = await db.query(
            `INSERT INTO products
            (category_id, name, description, price, stock, image_url, is_customizable)
            VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [
                category_id,
                name.trim(),
                description || null,
                Number(price),
                stockValue,
                imageUrl,
                customizable
            ]
        );

        res.status(201).json({
            success: true,
            message: 'Produk berhasil ditambahkan',
            data: {
                id: result.insertId,
                category_id,
                name: name.trim(),
                description: description || null,
                price: Number(price),
                stock: stockValue,
                image_url: imageUrl,
                is_customizable: customizable
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal menambahkan produk',
            error: error.message
        });
    }
};

// PUT: Mengedit produk
const updateProduct = async (req, res) => {
    try {
        const { id } = req.params;
        const {
            category_id,
            name,
            description,
            price,
            stock,
            is_customizable
        } = req.body;

        const [products] = await db.query(
            'SELECT * FROM products WHERE id = ?',
            [id]
        );

        if (products.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Produk tidak ditemukan'
            });
        }

        if (!category_id || !name || !name.trim() || price === undefined) {
            return res.status(400).json({
                success: false,
                message: 'Kategori, nama, dan harga wajib diisi'
            });
        }

        if (!Number.isFinite(Number(price)) || Number(price) < 0) {
            return res.status(400).json({
                success: false,
                message: 'Harga harus berupa angka dan tidak boleh negatif'
            });
        }

        const stockValue = stock === undefined ? 0 : Number(stock);

        if (!Number.isInteger(stockValue) || stockValue < 0) {
            return res.status(400).json({
                success: false,
                message: 'Stok harus berupa bilangan bulat dan tidak boleh negatif'
            });
        }

        const [categories] = await db.query(
            'SELECT id FROM categories WHERE id = ?',
            [category_id]
        );

        if (categories.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Kategori tidak ditemukan'
            });
        }

        let imageUrl = products[0].image_url;

        if (req.file) {
            const uploadedImage = await uploadToCloudinary(req.file.buffer);
            imageUrl = uploadedImage.secure_url;
        }

        const customizable =
            is_customizable === true ||
            is_customizable === 'true' ||
            is_customizable === '1' ? 1 : 0;

        await db.query(
            `UPDATE products
            SET category_id = ?,
                name = ?,
                description = ?,
                price = ?,
                stock = ?,
                image_url = ?,
                is_customizable = ?
            WHERE id = ?`,
            [
                category_id,
                name.trim(),
                description || null,
                Number(price),
                stockValue,
                imageUrl,
                customizable,
                id
            ]
        );

        res.status(200).json({
            success: true,
            message: 'Produk berhasil diperbarui'
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengedit produk',
            error: error.message
        });
    }
};

// DELETE: Menghapus produk
const deleteProduct = async (req, res) => {
    try {
        const { id } = req.params;

        const [products] = await db.query(
            'SELECT id FROM products WHERE id = ?',
            [id]
        );

        if (products.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Produk tidak ditemukan'
            });
        }

        await db.query(
            'DELETE FROM products WHERE id = ?',
            [id]
        );

        res.status(200).json({
            success: true,
            message: 'Produk berhasil dihapus'
        });
    } catch (error) {
        if (error.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json({
                success: false,
                message: 'Produk tidak bisa dihapus karena sudah digunakan dalam pesanan'
            });
        }

        res.status(500).json({
            success: false,
            message: 'Gagal menghapus produk',
            error: error.message
        });
    }
};

module.exports = {
    getProducts,
    getProductById,
    createProduct,
    updateProduct,
    deleteProduct
};
