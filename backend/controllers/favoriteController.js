
const db = require('../config/db');

// MENGAMBIL SEMUA FAVORITE
const getFavorites = async (req, res) => {
  try {
    const [favorites] = await db.query(
      `SELECT
        favorites.id,
        favorites.product_id,
        products.name,
        products.image_url,
        products.price,
        favorites.created_at
       FROM favorites
       JOIN products ON favorites.product_id = products.id
       WHERE favorites.user_id = ?
       ORDER BY favorites.created_at DESC`,
      [req.user.id]
    );

    res.status(200).json({
      success: true,
      data: favorites
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: 'Gagal mengambil Favorite'
    });
  }
};

// MENAMBAHKAN FAVORITE
const addFavorite = async (req, res) => {
  try {
    const { product_id } = req.body;

    if (!product_id) {
      return res.status(400).json({
        success: false,
        message: 'product_id wajib diisi'
      });
    }

    const [products] = await db.query(
      'SELECT id FROM products WHERE id = ?',
      [product_id]
    );

    if (products.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Produk tidak ditemukan'
      });
    }

    await db.query(
      `INSERT IGNORE INTO favorites (user_id, product_id)
       VALUES (?, ?)`,
      [req.user.id, product_id]
    );

    res.status(201).json({
      success: true,
      message: 'Produk berhasil ditambahkan ke Favorite'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: 'Gagal menambahkan Favorite'
    });
  }
};

// MENGHAPUS FAVORITE
const removeFavorite = async (req, res) => {
  try {
    const { productId } = req.params;

    const [result] = await db.query(
      'DELETE FROM favorites WHERE user_id = ? AND product_id = ?',
      [req.user.id, productId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Favorite tidak ditemukan'
      });
    }

    res.status(200).json({
      success: true,
      message: 'Favorite berhasil dihapus'
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: 'Gagal menghapus Favorite'
    });
  }
};

// MENGECEK STATUS FAVORITE
const checkFavorite = async (req, res) => {
  try {
    const { productId } = req.params;

    const [favorites] = await db.query(
      `SELECT id FROM favorites
       WHERE user_id = ? AND product_id = ?`,
      [req.user.id, productId]
    );

    res.status(200).json({
      success: true,
      isFavorite: favorites.length > 0
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: 'Gagal mengecek Favorite'
    });
  }
};

module.exports = {
  getFavorites,
  addFavorite,
  removeFavorite,
  checkFavorite
};
 