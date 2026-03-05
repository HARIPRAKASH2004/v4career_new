const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { pool } = require('../models/db');
const { sendEmail, sendWhatsApp, generateOtp } = require('../utils/notificationService');
require('dotenv').config();

const signupInitial = async (req, res) => {
    console.log('📥 Incoming signup-initial request:', req.body);
    const { name, fullName, displayName, email, phone, mobile, password } = req.body;
    const finalName = name || fullName || displayName;
    const finalPhone = phone || mobile;

    if (!finalName) return res.status(400).json({ message: 'Name is required' });

    try {
        // Check if user already exists
        let userResult = await pool.query('SELECT * FROM users WHERE email = $1 OR phone = $2', [email, finalPhone]);
        if (userResult.rows.length > 0) {
            return res.status(400).json({ message: 'User already exists' });
        }

        // Hash password
        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        // Create unverified user
        const newUser = await pool.query(
            'INSERT INTO users (name, email, phone, password, is_verified) VALUES ($1, $2, $3, $4, $5) RETURNING id',
            [finalName, email, finalPhone, hashedPassword, false]
        );

        // Generate and store OTP
        const otp = generateOtp();
        const expiryDate = new Date(Date.now() + 10 * 60 * 1000); // 10 mins expiry

        await pool.query('INSERT INTO otps (phone, otp, expiry) VALUES ($1, $2, $3)', [finalPhone, otp, expiryDate]);

        // Send notifications (Wrap in try-catch so it doesn't break if credentials are missing)
        console.log(`[TESTING] Generated OTP for ${finalPhone}: ${otp}`);

        try {
            await sendEmail(email, 'V4Career - OTP Verification', `Your OTP for signup is ${otp}. It expires in 10 minutes.`);
            await sendWhatsApp(finalPhone, `Your V4Career OTP is ${otp}. It expires in 10 minutes.`);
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
        const userResult = await pool.query('SELECT id, name, email, role FROM users WHERE phone = $1', [phone]);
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

        jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '1h' }, (err, token) => {
            if (err) throw err;
            res.json({ message: 'Signup successful', token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
        });
    } catch (err) {
        console.error(err.message);
        res.status(500).send('Server error');
    }
};

const login = async (req, res) => {
    const { identifier, email, password } = req.body;
    const loginId = identifier || email;

    try {
        let userResult = await pool.query('SELECT * FROM users WHERE email = $1 OR phone = $2', [loginId, loginId]);
        if (userResult.rows.length === 0) return res.status(400).json({ message: 'Invalid Credentials' });

        const user = userResult.rows[0];
        if (!user.is_verified) return res.status(400).json({ message: 'Account not verified.' });

        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) return res.status(400).json({ message: 'Invalid Credentials' });

        const payload = { user: { id: user.id, role: user.role } };
        jwt.sign(payload, process.env.JWT_SECRET, { expiresIn: '1h' }, async (err, token) => {
            if (err) throw err;
            try {
                const loginTime = new Date().toLocaleString();
                await sendEmail(user.email, 'V4Career - Login Alert', `Hello ${user.name}, you logged in at ${loginTime}.`);
            } catch (notifyErr) {
                console.warn('Login notification failed:', notifyErr.message);
            }
            res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
        });
    } catch (err) {
        res.status(500).send('Server error');
    }
};

const signup = async (req, res) => {
    const { name, fullName, displayName, email, mobile, phone, address, is_whatsapp_no, auth_provider, password } = req.body;
    const finalName = name || fullName || displayName;
    const finalPhone = mobile || phone;

    if (!finalName) return res.status(400).json({ message: 'Name is required' });

    try {
        let userResult = await pool.query('SELECT * FROM users WHERE email = $1 OR phone = $2', [email, finalPhone]);
        if (userResult.rows.length > 0) return res.status(400).json({ message: 'User already exists' });

        const salt = await bcrypt.genSalt(10);
        const hashedPassword = await bcrypt.hash(password, salt);

        const newUser = await pool.query(
            'INSERT INTO users (name, email, phone, password, address, is_whatsapp_no, auth_provider, is_verified) VALUES ($1, $2, $3, $4, $5, $6, $7, $8) RETURNING id, name, email',
            [finalName, email, finalPhone, hashedPassword, address, is_whatsapp_no, auth_provider, true]
        );

        res.status(201).json({ message: 'User created successfully', user: newUser.rows[0] });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const logout = async (req, res) => {
    res.json({ message: 'Logged out successfully' });
};

const refresh = async (req, res) => {
    const token = req.header('Authorization')?.replace('Bearer ', '');
    if (!token) return res.status(401).json({ message: 'No token' });
    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET, { ignoreExpiration: true });
        const newToken = jwt.sign({ user: decoded.user }, process.env.JWT_SECRET, { expiresIn: '1h' });
        res.json({ token: newToken });
    } catch (err) {
        res.status(401).json({ message: 'Invalid token' });
    }
};

const getMe = async (req, res) => {
    try {
        const userResult = await pool.query('SELECT id, name, email, phone, role FROM users WHERE id = $1', [req.user.id]);
        if (userResult.rows.length === 0) return res.status(404).json({ message: 'User not found' });
        res.json(userResult.rows[0]);
    } catch (err) {
        res.status(500).send('Server error');
    }
};

const sendOtp = async (req, res) => {
    const { phone } = req.body;

    if (!phone) {
        return res.status(400).json({ message: 'Phone is required' });
    }

    try {
        const otp = generateOtp();
        const expiryDate = new Date(Date.now() + 10 * 60 * 1000);

        await pool.query(
            'INSERT INTO otps (phone, otp, expiry) VALUES ($1, $2, $3)',
            [phone, otp, expiryDate]
        );

        console.log(`Generated OTP for ${phone}: ${otp}`);

        res.json({ message: 'OTP sent successfully' });

    } catch (err) {
        console.error(err.message);
        res.status(500).json({ message: 'Server error' });
    }
};

module.exports = { signupInitial, sendOtp, verifyOtp, login, getMe, signup, logout, refresh };
