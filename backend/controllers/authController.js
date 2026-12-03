
const db = require('../config/db');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const cloudinary = require('../config/cloudinary');
const streamifier = require('streamifier');

// REGISTER
const register = async (req, res) => {
    try {
        const { name, email, password } = req.body;

        if (!name || !email || !password) {
            return res.status(400).json({
                success: false,
                message: 'Nama, email, dan password wajib diisi'
            });
        }

        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (!emailRegex.test(email)) {
            return res.status(400).json({
                success: false,
                message: 'Format email tidak valid'
            });
        }

        if (password.length < 8) {
            return res.status(400).json({
                success: false,
                message: 'Password minimal 8 karakter'
            });
        }

        const [existingUsers] = await db.query(
            'SELECT id FROM users WHERE email = ?',
            [email.trim()]
        );

        if (existingUsers.length > 0) {
            return res.status(409).json({
                success: false,
                message: 'Email sudah terdaftar'
            });
        }

        const hashedPassword = await bcrypt.hash(password, 10);

        const [result] = await db.query(
            `INSERT INTO users (name, email, password, role)
             VALUES (?, ?, ?, ?)`,
            [name.trim(), email.trim(), hashedPassword, 'customer']
        );

        return res.status(201).json({
            success: true,
            message: 'Registrasi berhasil',
            data: {
                id: result.insertId,
                name: name.trim(),
                email: email.trim(),
                role: 'customer',
                profile_image: null
            }
        });
    } catch (error) {
        console.error('Register Error:', error);
        return res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat registrasi'
        });
    }
};

// LOGIN
const login = async (req, res) => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            return res.status(400).json({
                success: false,
                message: 'Email dan password wajib diisi'
            });
        }

        const [users] = await db.query(
            `SELECT id, name, email, password, role, profile_image
             FROM users WHERE email = ?`,
            [email.trim()]
        );

        if (users.length === 0) {
            return res.status(401).json({
                success: false,
                message: 'Email atau password salah'
            });
        }

        const user = users[0];
        const validPassword = await bcrypt.compare(password, user.password);

        if (!validPassword) {
            return res.status(401).json({
                success: false,
                message: 'Email atau password salah'
            });
        }

        const token = jwt.sign(
            { id: user.id, role: user.role },
            process.env.JWT_SECRET,
            { expiresIn: '7d' }
        );

        return res.status(200).json({
            success: true,
            message: 'Login berhasil',
            token,
            data: {
                id: user.id,
                name: user.name,
                email: user.email,
                role: user.role,
                profile_image: user.profile_image
            }
        });
    } catch (error) {
        console.error('Login Error:', error);
        return res.status(500).json({
            success: false,
            message: 'Terjadi kesalahan saat login'
        });
    }
};

// GET PROFILE
const getProfile = async (req, res) => {
    try {
        const [users] = await db.query(
            `SELECT id, name, email, role, profile_image, created_at
             FROM users WHERE id = ?`,
            [req.user.id]
        );

        if (users.length === 0) {
            return res.status(404).json({
                success: false,
                message: 'User tidak ditemukan'
            });
        }

        return res.status(200).json({
            success: true,
            message: 'Berhasil mengambil profil',
            data: users[0]
        });
    } catch (error) {
        console.error('Get Profile Error:', error);
        return res.status(500).json({
            success: false,
            message: 'Gagal mengambil data profil'
        });
    }
};

// UPDATE PROFILE
const updateProfile = async (req, res) => {
    try {
        const { name, email } = req.body;
        const userId = req.user.id;

        if (!name || !email || !name.trim() || !email.trim()) {
            return res.status(400).json({
                success: false,
                message: 'Nama dan email wajib diisi'
            });
        }

        const cleanName = name.trim();
        const cleanEmail = email.trim().toLowerCase();

        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (!emailRegex.test(cleanEmail)) {
            return res.status(400).json({
                success: false,
                message: 'Format email tidak valid'
            });
        }

        const [existingUsers] = await db.query(
            'SELECT id FROM users WHERE email = ? AND id != ?',
            [cleanEmail, userId]
        );

        if (existingUsers.length > 0) {
            return res.status(409).json({
                success: false,
                message: 'Email sudah digunakan akun lain'
            });
        }

        await db.query(
            'UPDATE users SET name = ?, email = ? WHERE id = ?',
            [cleanName, cleanEmail, userId]
        );

        const [updatedUsers] = await db.query(
            `SELECT id, name, email, role, profile_image
             FROM users WHERE id = ?`,
            [userId]
        );

        return res.status(200).json({
            success: true,
            message: 'Profil berhasil diperbarui',
            data: updatedUsers[0]
        });
    } catch (error) {
        console.error('Update Profile Error:', error);
        return res.status(500).json({
            success: false,
            message: 'Gagal memperbarui profil'
        });
    }
};

// UPLOAD PROFILE IMAGE
const uploadProfileImage = async (req, res) => {
    try {
        if (!req.file) {
            return res.status(400).json({
                success: false,
                message: 'Foto profil wajib dipilih'
            });
        }

        const uploadResult = await new Promise((resolve, reject) => {
            const uploadStream = cloudinary.uploader.upload_stream(
                {
                    folder: 'orella/profile',
                    resource_type: 'image'
                },
                (error, result) => {
                    if (error) reject(error);
                    else resolve(result);
                }
            );

            streamifier.createReadStream(req.file.buffer)
                .pipe(uploadStream);
        });

        const imageUrl = uploadResult.secure_url;

        await db.query(
            'UPDATE users SET profile_image = ? WHERE id = ?',
            [imageUrl, req.user.id]
        );

        return res.status(200).json({
            success: true,
            message: 'Foto profil berhasil diperbarui',
            data: { profile_image: imageUrl }
        });
    } catch (error) {
        console.error('Upload Profile Image Error:', error);
        return res.status(500).json({
            success: false,
            message: 'Gagal mengupload foto profil'
        });
    }
};

module.exports = {
    register,
    login,
    getProfile,
    updateProfile,
    uploadProfileImage
};
