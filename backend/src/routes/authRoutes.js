const express = require('express');
const router = express.Router();
const { signupInitial, sendOtp, verifyOtp, login, getMe, signup, logout, refresh } = require('../controllers/authController');

const authMiddleware = require('../middleware/authMiddleware');

router.post('/signup-initial', signupInitial);
router.post('/send-otp', sendOtp);
router.post('/verify-otp', verifyOtp);
router.post('/login', login);
router.post('/signup', signup);
router.post('/logout', logout);
router.post('/refresh', refresh);
router.get('/me', authMiddleware, getMe);

module.exports = router;
