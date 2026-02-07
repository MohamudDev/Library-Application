const express = require('express');
const router = express.Router();
const {
    issueBook,
    returnBook,
    reserveBook,
} = require('../controllers/circulationController');
const { protect, authorize } = require('../middleware/authMiddleware');

router.post('/issue', protect, authorize('Librarian', 'Admin'), issueBook);
router.post('/return', protect, authorize('Librarian', 'Admin'), returnBook);
router.post('/reserve', protect, authorize('Student'), reserveBook);

module.exports = router;
