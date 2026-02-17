const express = require('express');
const router = express.Router();
const { signupInitial, verifyOtp, login } = require('../controllers/authController');

router.post('/signup-initial', signupInitial);
router.post('/verify-otp', verifyOtp);
router.post('/login', login);

module.exports = router;
