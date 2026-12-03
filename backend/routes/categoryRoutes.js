const express = require('express');
const router = express.Router();

const {
    getCategories,
    getCategoryById,
    createCategory,
    updateCategory,
    deleteCategory
} = require('../controllers/categoryController');

const authMiddleware = require('../middleware/authMiddleware');
const roleMiddleware = require('../middleware/roleMiddleware');

// Semua orang boleh melihat kategori
router.get('/', getCategories);
router.get('/:id', getCategoryById);

// Hanya admin yang boleh mengelola kategori
router.post(
    '/',
    authMiddleware,
    roleMiddleware('admin'),
    createCategory
);

router.put(
    '/:id',
    authMiddleware,
    roleMiddleware('admin'),
    updateCategory
);

router.delete(
    '/:id',
    authMiddleware,
    roleMiddleware('admin'),
    deleteCategory
);

module.exports = router;
