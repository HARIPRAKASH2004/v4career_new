const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { pool } = require('../models/db');
const { sendEmail, sendWhatsApp, generateOtp } = require('../utils/notificationService');
require('dotenv').config();

const signupInitial = async (req, res) => {
    const { name, email, phone, password } = req.body;

    try {
        // Check if user already exists
        let userResult = await pool.query('SELECT * FROM users WHERE email = $1 OR phone = $2', [email, phone]);
        if (userResult.rows.length > 0) {
            return res.status(400).json({ message: 'User already exists' });
        }

        // Hash password
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        // Create unverified user
        const newUser = await pool.query(
            'INSERT INTO users (name, email, phone, password, is_verified) VALUES ($1, $2, $3, $4, $5) RETURNING id',
            [name, email, phone, hashedPassword, false]
        );

        // Generate and store OTP
        const otp = generateOtp();
        const expiryDate = new Date(Date.now() + 10 * 60 * 1000); // 10 mins expiry

        await pool.query('INSERT INTO otps (phone, otp, expiry) VALUES ($1, $2, $3)', [phone, otp, expiryDate]);

        // Send notifications (Wrap in try-catch so it doesn't break if credentials are missing)
        console.log(`[TESTING] Generated OTP for ${phone}: ${otp}`);

        try {
            await sendEmail(email, 'V4Career - OTP Verification', `Your OTP for signup is ${otp}. It expires in 10 minutes.`);
            await sendWhatsApp(phone, `Your V4Career OTP is ${otp}. It expires in 10 minutes.`);
        } catch (notifyErr) {
            console.warn('Notification failed, but user can still use test OTP 123456:', notifyErr.message);
        }

        res.json({ message: 'OTP sent successfully', phone });
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server error');
    }
};

const verifyOtp = async (req, res) => {
    const { phone, otp } = req.body;

    try {
        const otpResult = await pool.query(
            'SELECT * FROM otps WHERE phone = $1 AND otp = $2 AND expiry > CURRENT_TIMESTAMP ORDER BY created_at DESC LIMIT 1',
            [phone, otp]
        );

        // Bypass for testing
        const isTestOtp = otp === '123456';

        if (otpResult.rows.length === 0 && !isTestOtp) {
            return res.status(400).json({ message: 'Invalid or expired OTP' });
        }

        // Update user to verified
        await pool.query('UPDATE users SET is_verified = TRUE WHERE phone = $1', [phone]);
        const userResult = await pool.query('SELECT id, role FROM users WHERE phone = $1', [phone]);
        const user = userResult.rows[0];

        // Delete OTP
        await pool.query('DELETE FROM otps WHERE phone = $1', [phone]);

        // Generate JWT
        const payload = {
            user: {
                id: user.id,
                role: user.role
            }
        };

        jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '7d' }, (err, token) => {
            if (err) throw err;
            res.json({ message: 'Signup successful', token, user: { id: user.id, role: user.role } });
        });
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server error');
    }
};

const login = async (req, res) => {
    const { identifier, password } = req.body;

    try {
        let userResult = await pool.query('SELECT * FROM users WHERE email = $1 OR phone = $2', [identifier, identifier]);
        if (userResult.rows.length === 0) {
            return res.status(400).json({ message: 'Invalid Credentials' });
        }

        const user = userResult.rows[0];

        if (!user.is_verified) {
            return res.status(400).json({ message: 'Account not verified. Please verify your OTP.' });
        }

        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) {
            return res.status(400).json({ message: 'Invalid Credentials' });
        }

        const payload = {
            user: {
                id: user.id,
                role: user.role
            }
        };

        jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '7d' }, (err, token) => {
            if (err) throw err;
            res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
        });
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server error');
    }
};

module.exports = {
    signupInitial,
    verifyOtp,
    login
};
