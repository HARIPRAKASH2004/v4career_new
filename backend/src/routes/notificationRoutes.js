const express = require('express');
const router = express.Router();
const notificationController = require('../controllers/notificationController');

// Trigger Payment Notifications
router.post('/payment-success', notificationController.handlePaymentSuccess);

// Trigger Signup OTP
router.post('/signup-otp', notificationController.handleSignupOTP);

// Send Admin Announcement
router.post('/announcement', notificationController.handleAnnouncement);

// Get All Logs
router.get('/logs', notificationController.getLogs);

// Delete a Log
router.delete('/log/:id', notificationController.deleteLog);

module.exports = router;
