
require('dotenv').config();

const express = require('express');
const cors = require('cors');
const db = require('./config/db');

const app = express();

const authRoutes = require('./routes/authRoutes');
const categoryRoutes = require('./routes/categoryRoutes');
const productRoutes = require('./routes/productRoutes');
const orderRoutes = require('./routes/orderRoutes');
const favoriteRoutes = require('./routes/favorite');
const userRoutes = require('./routes/userRoutes');

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/categories', categoryRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/favorites', favoriteRoutes);
app.use('/api/users', userRoutes);

// Test endpoint
app.get('/', (req, res) => {
    res.status(200).json({
        success: true,
        message: 'ORELLA API berhasil berjalan!'
    });
});

// Test koneksi database
app.get('/api/test-db', async (req, res) => {
    try {
        const [result] = await db.query(
            'SELECT DATABASE() AS database_name'
        );

        res.status(200).json({
            success: true,
            message: 'Database berhasil terhubung',
            database: result[0].database_name
        });
    } catch (error) {
        console.error('Database error:', error.message);

        res.status(500).json({
            success: false,
            message: 'Database gagal terhubung'
        });
    }
});

// Error handler
app.use((err, req, res, next) => {
    console.error(err);

    if (err instanceof require('multer').MulterError) {
        return res.status(400).json({
            success: false,
            message: err.code === 'LIMIT_FILE_SIZE'
                ? 'Ukuran gambar maksimal 2 MB'
                : 'Upload gambar gagal'
        });
    }

    res.status(500).json({
        success: false,
        message: err.message || 'Terjadi kesalahan pada server'
    });
});

// Export Express app untuk Vercel
module.exports = app;

// Jalankan server hanya ketika di lokal
if (!process.env.VERCEL) {
    const PORT = process.env.PORT || 3000;

    const startServer = async () => {
        try {
            const connection = await db.getConnection();

            console.log('MySQL berhasil terhubung!');

            connection.release();

            app.listen(PORT, () => {
                console.log(`ORELLA API berjalan di port ${PORT}`);
                console.log(`http://localhost:${PORT}`);
            });
        } catch (error) {
            console.error(
                'Koneksi database gagal:',
                error.message
            );

            process.exit(1);
        }
    };

    startServer();
}
