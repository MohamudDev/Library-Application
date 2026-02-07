const express = require('express');
const router = express.Router();
const multer = require('multer');
const path = require('path');
const { protect, authorize } = require('../middleware/authMiddleware');

// Storage configuration
const storage = multer.diskStorage({
    destination: (req, file, cb) => {
        cb(null, 'uploads/');
    },
    filename: (req, file, cb) => {
        cb(null, `${file.fieldname}-${Date.now()}${path.extname(file.originalname)}`);
    }
});

// File filter
const fileFilter = (req, file, cb) => {
    console.log('Filtering file:', file.originalname, 'Mimetype:', file.mimetype);
    const filetypes = /jpe?g|png|webp|jfif/;
    const mimetypes = /image\/jpeg|image\/jpg|image\/png|image\/webp|application\/octet-stream/;

    const extname = filetypes.test(path.extname(file.originalname).toLowerCase());
    const mimetype = mimetypes.test(file.mimetype);

    if (extname || mimetype) {
        cb(null, true);
    } else {
        cb(new Error('Images only (jpeg, jpg, png, webp, jfif)!'), false);
    }
};

const upload = multer({
    storage,
    fileFilter,
    limits: { fileSize: 5 * 1024 * 1024 } // 5MB limit
});

// @desc    Upload an image
// @route   POST /api/upload
// @access  Private/Librarian/Admin
router.post('/', protect, authorize('Librarian', 'Admin'), upload.single('image'), (req, res) => {
    if (!req.file) {
        res.status(400);
        throw new Error('Please upload an image');
    }

    // We return localhost:5000 because that's where the backend is
    const baseUrl = process.env.NODE_ENV === 'production' ? '' : 'http://localhost:5000';
    res.json({
        imageUrl: `${baseUrl}/uploads/${req.file.filename}`
    });
});

module.exports = router;
