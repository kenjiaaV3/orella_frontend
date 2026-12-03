const express = require('express');
const router = express.Router();

const {
    createOrder,
    getMyOrders,
    getAllOrders,
    getOrderById,
    updateOrderStatus
} = require('../controllers/orderController');

const authMiddleware = require('../middleware/authMiddleware');
const roleMiddleware = require('../middleware/roleMiddleware');

// Semua endpoint pesanan harus login
router.use(authMiddleware);

// CUSTOMER: Membuat pesanan
router.post(
    '/',
    roleMiddleware('customer'),
    createOrder
);

// CUSTOMER: Melihat riwayat pesanan sendiri
router.get(
    '/my-orders',
    roleMiddleware('customer'),
    getMyOrders
);

// ADMIN: Melihat semua pesanan
router.get(
    '/admin',
    roleMiddleware('admin'),
    getAllOrders
);

// ADMIN: Mengubah status pesanan
router.patch(
    '/:id/status',
    roleMiddleware('admin'),
    updateOrderStatus
);

// CUSTOMER / ADMIN: Melihat detail pesanan
router.get('/:id', getOrderById);

module.exports = router;
