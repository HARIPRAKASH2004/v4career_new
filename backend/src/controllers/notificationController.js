const notificationService = require('../services/notificationService');
const { pool } = require('../models/db');

class NotificationController {
    /**
     * Trigger: Payment Successful
     */
    async handlePaymentSuccess(req, res) {
        const { userId, email, phone, amount, isWhatsAppSelected } = req.body;
        const message = `Payment of ₹${amount} was successful. Thank you for choosing V4Career!`;

        try {
            // Send Email
            const emailRes = await notificationService.sendEmail(userId, email, 'Payment Successful - V4Career', message);

            // Send WhatsApp/SMS
            const mobileRes = await notificationService.sendMobileNotification(userId, phone, message, isWhatsAppSelected);

            res.status(200).json({
                message: 'Payment notifications triggered',
                emailStatus: emailRes.success ? 'sent' : 'failed',
                mobileStatus: mobileRes.success ? 'sent' : 'failed',
                mobileType: mobileRes.type
            });
        } catch (error) {
            res.status(500).json({ error: 'Failed to process payment notifications', details: error.message });
        }
    }

    /**
     * Trigger: User Signup OTP
     */
    async handleSignupOTP(req, res) {
        const { userId, email, phone, otp, isWhatsAppSelected } = req.body;
        const message = `Your V4Career verification code is: ${otp}. Do not share it with anyone.`;

        try {
            // For registration, we usually prioritize mobile for OTP, but can send email too
            await notificationService.sendEmail(userId, email, 'Verify your Account - V4Career', message);
            const mobileRes = await notificationService.sendMobileNotification(userId, phone, message, isWhatsAppSelected);

            res.status(200).json({
                message: 'OTP sent successfully',
                mobileType: mobileRes.type
            });
        } catch (error) {
            res.status(500).json({ error: 'Failed to send OTP', details: error.message });
        }
    }

    /**
     * Trigger: Admin Announcement
     */
    async handleAnnouncement(req, res) {
        const { adminId, title, message, targetUsers } = req.body; // targetUsers is an array of {id, email, phone, isWhatsApp}

        try {
            const results = await Promise.all(targetUsers.map(async (user) => {
                const emailRes = await notificationService.sendEmail(user.id, user.email, title, message);
                const mobileRes = await notificationService.sendMobileNotification(user.id, user.phone, message, user.isWhatsApp);

                return {
                    userId: user.id,
                    email: emailRes.success,
                    mobile: mobileRes.success
                };
            }));

            res.status(200).json({
                message: 'Announcement sent to users',
                delivered: results
            });
        } catch (error) {
            res.status(500).json({ error: 'Failed to send announcements', details: error.message });
        }
    }

    /**
     * Get All Notification Logs
     */
    async getLogs(req, res) {
        try {
            const result = await pool.query('SELECT * FROM notification_logs ORDER BY created_at DESC');
            res.json(result.rows);
        } catch (error) {
            res.status(500).json({ error: error.message });
        }
    }

    /**
     * Delete a Notification Log
     */
    async deleteLog(req, res) {
        try {
            const result = await pool.query('DELETE FROM notification_logs WHERE id = $1 RETURNING *', [req.params.id]);
            if (result.rows.length === 0) return res.status(404).json({ message: 'Log not found' });
            res.json({ message: 'Notification log deleted' });
        } catch (error) {
            res.status(500).json({ error: error.message });
        }
    }
}

module.exports = new NotificationController();
