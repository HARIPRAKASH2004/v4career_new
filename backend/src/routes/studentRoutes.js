const express = require('express');
const router = express.Router();
const { submitEnquiry } = require('../controllers/studentController');
const authMiddleware = require('../middleware/authMiddleware');

router.post('/enquiry', authMiddleware, submitEnquiry);

module.exports = router;
