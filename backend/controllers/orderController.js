const db = require('../config/db');
const crypto = require('crypto');

// CUSTOMER: Membuat pesanan
const createOrder = async (req, res) => {
    const connection = await db.getConnection();

    try {
        const userId = req.user.id;
        const { shipping_address, items } = req.body;

        if (!shipping_address || !shipping_address.trim()) {
            return res.status(400).json({
                success: false,
                message: 'Alamat pengiriman wajib diisi'
            });
        }

        if (!Array.isArray(items) || items.length === 0) {
            return res.status(400).json({
                success: false,
                message: 'Pesanan harus memiliki minimal satu produk'
            });
        }

        // Validasi isi keranjang
        for (const item of items) {
            if (
                !Number.isInteger(Number(item.product_id)) ||
                Number(item.product_id) <= 0 ||
                !Number.isInteger(Number(item.quantity)) ||
                Number(item.quantity) <= 0
            ) {
                return res.status(400).json({
                    success: false,
                    message: 'Product ID dan quantity harus berupa bilangan bulat positif'
                });
            }
        }

        await connection.beginTransaction();

        let totalPrice = 0;
        const orderItems = [];

        // Periksa produk dan stok dari database
        for (const item of items) {
            const [products] = await connection.query(
                `SELECT id, name, price, stock
                 FROM products
                 WHERE id = ?
                 FOR UPDATE`,
                [item.product_id]
            );

            if (products.length === 0) {
                throw new Error(`Produk dengan ID ${item.product_id} tidak ditemukan`);
            }

            const product = products[0];
            const quantity = Number(item.quantity);

            if (product.stock < quantity) {
                throw new Error(`Stok produk ${product.name} tidak mencukupi`);
            }

            const price = Number(product.price);
            const subtotal = price * quantity;

            totalPrice += subtotal;

            orderItems.push({
                product_id: product.id,
                quantity,
                price,
                subtotal,
                custom_text: item.custom_text || null,
                custom_color: item.custom_color || null,
                custom_note: item.custom_note || null
            });
        }

        const orderCode =
            `ORE-${Date.now()}-${crypto.randomBytes(2).toString('hex').toUpperCase()}`;

        // Simpan data utama pesanan
        const [orderResult] = await connection.query(
            `INSERT INTO orders
             (user_id, order_code, total_price, shipping_address, status, payment_status)
             VALUES (?, ?, ?, ?, 'pending', 'unpaid')`,
            [userId, orderCode, totalPrice, shipping_address.trim()]
        );

        const orderId = orderResult.insertId;

        // Simpan detail dan kurangi stok
        for (const item of orderItems) {
            await connection.query(
                `INSERT INTO order_details
                 (order_id, product_id, quantity, price, custom_text, custom_color, custom_note, subtotal)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
                [
                    orderId,
                    item.product_id,
                    item.quantity,
                    item.price,
                    item.custom_text,
                    item.custom_color,
                    item.custom_note,
                    item.subtotal
                ]
            );

            await connection.query(
                'UPDATE products SET stock = stock - ? WHERE id = ?',
                [item.quantity, item.product_id]
            );
        }

        await connection.commit();

        res.status(201).json({
            success: true,
            message: 'Pesanan berhasil dibuat',
            data: {
                id: orderId,
                order_code: orderCode,
                total_price: totalPrice,
                status: 'pending',
                payment_status: 'unpaid',
                items: orderItems
            }
        });

    } catch (error) {
        await connection.rollback();

        res.status(400).json({
            success: false,
            message: error.message || 'Gagal membuat pesanan'
        });
    } finally {
        connection.release();
    }
};

// CUSTOMER: Melihat pesanan milik sendiri
const getMyOrders = async (req, res) => {
    try {
        const [orders] = await db.query(
            `SELECT *
             FROM orders
             WHERE user_id = ?
             ORDER BY id DESC`,
            [req.user.id]
        );

        res.status(200).json({
            success: true,
            message: 'Riwayat pesanan berhasil diambil',
            data: orders
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil riwayat pesanan',
            error: error.message
        });
    }
};

// ADMIN: Melihat semua pesanan
const getAllOrders = async (req, res) => {
    try {
        const [orders] = await db.query(
            `SELECT
                o.*,
                u.name AS customer_name,
                u.email AS customer_email
             FROM orders o
             JOIN users u ON o.user_id = u.id
             ORDER BY o.id DESC`
        );

        res.status(200).json({
            success: true,
            message: 'Semua pesanan berhasil diambil',
            data: orders
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil semua pesanan',
            error: error.message
        });
    }
};

// CUSTOMER / ADMIN: Melihat detail pesanan
const getOrderById = async (req, res) => {
    try {
        const { id } = req.params;

        const [orders] = await db.query(
            `SELECT
                o.*,
                u.name AS customer_name,
                u.email AS customer_email
             FROM orders o
             JOIN users u ON o.user_id = u.id
             WHERE o.id = ?`,
            [id]
        );

        if (orders.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'Pesanan tidak ditemukan'
            });
        }

        const order = orders[0];

        // Customer hanya boleh melihat pesanan miliknya
        if (
            req.user.role !== 'admin' &&
            Number(order.user_id) !== Number(req.user.id)
        ) {
            return res.status(403).json({
                success: false,
                message: 'Kamu tidak memiliki akses ke pesanan ini'
            });
        }

        const [details] = await db.query(
            `SELECT
                od.*,
                p.name AS product_name,
                p.image_url AS product_image
             FROM order_details od
             JOIN products p ON od.product_id = p.id
             WHERE od.order_id = ?`,
            [id]
        );

        res.status(200).json({
            success: true,
            message: 'Detail pesanan berhasil diambil',
            data: {
                ...order,
                items: details
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengambil detail pesanan',
            error: error.message
        });
    }
};

// ADMIN: Mengubah status pesanan
const updateOrderStatus = async (req, res) => {
    try {
        const { id } = req.params;
        const { status } = req.body;

        const allowedStatus = [
            'pending',
            'processing',
            'shipped',
            'completed',
            'cancelled'
        ];

        if (!allowedStatus.includes(status)) {
            return res.status(400).json({
                success: false,
                message: 'Status pesanan tidak valid'
            });
        }

        const connection = await db.getConnection();

        try {
            await connection.beginTransaction();

            const [orders] = await connection.query(
                'SELECT * FROM orders WHERE id = ? FOR UPDATE',
                [id]
            );

            if (orders.length === 0) {
                await connection.rollback();

                return res.status(404).json({
                    success: false,
                    message: 'Pesanan tidak ditemukan'
                });
            }

            const currentOrder = orders[0];

            if (
                currentOrder.status === 'cancelled' ||
                currentOrder.status === 'completed'
            ) {
                await connection.rollback();

                return res.status(400).json({
                    success: false,
                    message: 'Pesanan yang sudah selesai atau dibatalkan tidak dapat diubah lagi'
                });
            }

            // Pembatalan hanya diperbolehkan sebelum dikirim
            if (
                status === 'cancelled' &&
                !['pending', 'processing'].includes(currentOrder.status)
            ) {
                await connection.rollback();

                return res.status(400).json({
                    success: false,
                    message: 'Pesanan yang sudah dikirim tidak dapat dibatalkan melalui fitur ini'
                });
            }

            // Jika dibatalkan, kembalikan stok produk
            if (status === 'cancelled') {
                const [details] = await connection.query(
                    'SELECT product_id, quantity FROM order_details WHERE order_id = ?',
                    [id]
                );

                for (const item of details) {
                    await connection.query(
                        'UPDATE products SET stock = stock + ? WHERE id = ?',
                        [item.quantity, item.product_id]
                    );
                }
            }

            await connection.query(
                'UPDATE orders SET status = ? WHERE id = ?',
                [status, id]
            );

            await connection.commit();

            res.status(200).json({
                success: true,
                message: 'Status pesanan berhasil diperbarui',
                data: {
                    id: Number(id),
                    status
                }
            });
        } catch (error) {
            await connection.rollback();
            throw error;
        } finally {
            connection.release();
        }
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Gagal mengubah status pesanan',
            error: error.message
        });
    }
};

module.exports = {
    createOrder,
    getMyOrders,
    getAllOrders,
    getOrderById,
    updateOrderStatus
};
