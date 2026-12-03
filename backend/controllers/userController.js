
const db = require('../config/db');

// Mengambil semua data pelanggan
const getAllCustomers = async (req, res) => {
    try {
        const [customers] = await db.query(
            `SELECT id, name, email, role
             FROM users
             WHERE role = 'customer'
             ORDER BY id DESC`
        );

        res.status(200).json({
            success: true,
            message: 'Data pelanggan berhasil diambil',
            data: customers
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil data pelanggan',
            error: error.message
        });
    }
};

// Mengambil detail pelanggan berdasarkan ID
const getCustomerById = async (req, res) => {
    try {
        const { id } = req.params;

        const [customers] = await db.query(
            `SELECT id, name, email, role
             FROM users
             WHERE id = ? AND role = 'customer'`,
            [id]
        );

        if (customers.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Pelanggan tidak ditemukan'
            });
        }

        res.status(200).json({
            success: true,
            message: 'Detail pelanggan berhasil diambil',
            data: customers[0]
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil detail pelanggan',
            error: error.message
        });
    }
};

module.exports = {
    getAllCustomers,
    getCustomerById
};
