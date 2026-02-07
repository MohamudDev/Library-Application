const express = require('express');
const router = express.Router();
const { getAnalytics, getDefaulters } = require('../controllers/adminController');
const { protect, authorize } = require('../middleware/authMiddleware');

router.get('/analytics', protect, authorize('Admin'), getAnalytics);
router.get('/defaulters', protect, authorize('Admin', 'Librarian'), getDefaulters);

module.exports = router;
