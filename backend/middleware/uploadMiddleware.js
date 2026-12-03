
const multer = require('multer');
const path = require('path');

// Penyimpanan sementara di memory sebelum dikirim ke Cloudinary
const storage = multer.memoryStorage();

// Format gambar yang diperbolehkan
const allowedMimeTypes = [
    'image/jpeg',
    'image/png',
    'image/webp'
];

const allowedExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.webp'
];

// Validasi gambar
const fileFilter = (req, file, cb) => {
    console.log('NAMA FILE:', file.originalname);
console.log('MIME TYPE:', file.mimetype);
    const extension = path.extname(file.originalname).toLowerCase();
    const mimeType = (file.mimetype || '').toLowerCase();

    if (
        allowedExtensions.includes(extension) &&
        allowedMimeTypes.includes(mimeType)
    ) {
        return cb(null, true);
    }

    return cb(
        new Error('Format gambar harus JPG, JPEG, PNG, atau WEBP')
    );
};

// Konfigurasi Multer
const upload = multer({
    storage: storage,
    limits: {
        fileSize: 2 * 1024 * 1024
    },
    fileFilter: fileFilter
});

// Export middleware
module.exports = upload;
