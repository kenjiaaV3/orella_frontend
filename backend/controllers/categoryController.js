const db = require('../config/db');

// GET: Menampilkan semua kategori
const getCategories = async (req, res) => {
    try {
        const [categories] = await db.query(
            'SELECT * FROM categories ORDER BY id DESC'
        );

        res.status(200).json({
            success: true,
            message: 'Data kategori berhasil diambil',
            data: categories
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil data kategori',
            error: error.message
        });
    }
};

// GET: Menampilkan kategori berdasarkan ID
const getCategoryById = async (req, res) => {
    try {
        const { id } = req.params;

        const [categories] = await db.query(
            'SELECT * FROM categories WHERE id = ?',
            [id]
        );

        if (categories.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Kategori tidak ditemukan'
            });
        }

        res.status(200).json({
            success: true,
            message: 'Kategori berhasil ditemukan',
            data: categories[0]
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil kategori',
            error: error.message
        });
    }
};

// POST: Menambahkan kategori
const createCategory = async (req, res) => {
    try {
        const { name, description } = req.body;

        if (!name || !name.trim()) {
            return res.status(400).json({
                success: false,
                message: 'Nama kategori wajib diisi'
            });
        }

        const [existing] = await db.query(
            'SELECT id FROM categories WHERE name = ?',
            [name.trim()]
        );

        if (existing.length > 0) {
            return res.status(409).json({
                success: false,
                message: 'Nama kategori sudah digunakan'
            });
        }

        const [result] = await db.query(
            'INSERT INTO categories (name, description) VALUES (?, ?)',
            [name.trim(), description || null]
        );

        res.status(201).json({
            success: true,
            message: 'Kategori berhasil ditambahkan',
            data: {
                id: result.insertId,
                name: name.trim(),
                description: description || null
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal menambahkan kategori',
            error: error.message
        });
    }
};

// PUT: Mengedit kategori
const updateCategory = async (req, res) => {
    try {
        const { id } = req.params;
        const { name, description } = req.body;

        if (!name || !name.trim()) {
            return res.status(400).json({
                success: false,
                message: 'Nama kategori wajib diisi'
            });
        }

        const [category] = await db.query(
            'SELECT id FROM categories WHERE id = ?',
            [id]
        );

        if (category.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Kategori tidak ditemukan'
            });
        }

        const [existing] = await db.query(
            'SELECT id FROM categories WHERE name = ? AND id != ?',
            [name.trim(), id]
        );

        if (existing.length > 0) {
            return res.status(409).json({
                success: false,
                message: 'Nama kategori sudah digunakan'
            });
        }

        await db.query(
            'UPDATE categories SET name = ?, description = ? WHERE id = ?',
            [name.trim(), description || null, id]
        );

        res.status(200).json({
            success: true,
            message: 'Kategori berhasil diperbarui'
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengedit kategori',
            error: error.message
        });
    }
};

// DELETE: Menghapus kategori
const deleteCategory = async (req, res) => {
    try {
        const { id } = req.params;

        const [category] = await db.query(
            'SELECT id FROM categories WHERE id = ?',
            [id]
        );

        if (category.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Kategori tidak ditemukan'
            });
        }

        await db.query(
            'DELETE FROM categories WHERE id = ?',
            [id]
        );

        res.status(200).json({
            success: true,
            message: 'Kategori berhasil dihapus'
        });
    } catch (error) {
        if (error.code === 'ER_ROW_IS_REFERENCED_2') {
            return res.status(409).json({
                success: false,
                message: 'Kategori tidak bisa dihapus karena masih digunakan oleh produk'
            });
        }

        res.status(500).json({
            success: false,
            message: 'Gagal menghapus kategori',
            error: error.message
        });
    }
};

module.exports = {
    getCategories,
    getCategoryById,
    createCategory,
    updateCategory,
    deleteCategory
};
