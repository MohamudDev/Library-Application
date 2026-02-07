const express = require('express');
const router = express.Router();
const {
    getBooks,
    getBookById,
    createBook,
    updateBook,
    deleteBook,
} = require('../controllers/bookController');
const { protect, authorize } = require('../middleware/authMiddleware');

router.route('/')
    .get(getBooks)
    .post(protect, authorize('Librarian', 'Admin'), createBook);

router.route('/:id')
    .get(getBookById)
    .put(protect, authorize('Librarian', 'Admin'), updateBook)
    .delete(protect, authorize('Admin'), deleteBook);

module.exports = router;
