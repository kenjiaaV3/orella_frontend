
const express = require('express');
const router = express.Router();

const {
  getFavorites,
  addFavorite,
  removeFavorite,
  checkFavorite
} = require('../controllers/favoriteController');

const authMiddleware = require('../middleware/authMiddleware');

// Mengambil semua produk Favorite
router.get('/', authMiddleware, getFavorites);

// Menambahkan produk ke Favorite
router.post('/', authMiddleware, addFavorite);

// Menghapus produk dari Favorite
router.delete('/:productId', authMiddleware, removeFavorite);

// Mengecek status Favorite produk
router.get('/check/:productId', authMiddleware, checkFavorite);

module.exports = router;
