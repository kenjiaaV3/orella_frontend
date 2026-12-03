
const express = require('express');
const router = express.Router();

const {
    getAllCustomers,
    getCustomerById
} = require('../controllers/userController');

const authMiddleware = require('../middleware/authMiddleware');
const roleMiddleware = require('../middleware/roleMiddleware');

// Hanya admin yang bisa melihat data pelanggan
router.get(
    '/',
    authMiddleware,
    roleMiddleware('admin'),
    getAllCustomers
);

router.get(
    '/:id',
    authMiddleware,
    roleMiddleware('admin'),
    getCustomerById
);

module.exports = router;
