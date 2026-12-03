
const express = require('express');
const router = express.Router();
const multer = require('multer');

const {
    register,
    login,
    getProfile,
    updateProfile,
    uploadProfileImage
} = require('../controllers/authController');

const authMiddleware = require('../middleware/authMiddleware');

const storage = multer.memoryStorage();

const upload = multer({
    storage,
    limits: {
        fileSize: 5 * 1024 * 1024
    },
    fileFilter: (req, file, callback) => {
        const allowedMimeTypes = [
            'image/jpeg',
            'image/jpg',
            'image/png',
            'image/x-png',
            'image/webp'
        ];

        const allowedExtensions = [
            '.jpg',
            '.jpeg',
            '.png',
            '.webp'
        ];

        const extension = file.originalname
            .toLowerCase()
            .slice(file.originalname.lastIndexOf('.'));

        const validMime = allowedMimeTypes.includes(
            file.mimetype.toLowerCase()
        );

        const validExtension = allowedExtensions.includes(extension);

        if (validMime || validExtension) {
            callback(null, true);
        } else {
            callback(new Error('Format gambar harus JPG, PNG, atau WEBP'));
        }
    }
});

router.post('/register', register);
router.post('/login', login);

router.get('/profile', authMiddleware, getProfile);
router.put('/profile', authMiddleware, updateProfile);

router.post(
    '/profile/image',
    authMiddleware,
    upload.single('image'),
    uploadProfileImage
);

module.exports = router;
