const nodemailer = require('nodemailer');
const twilio = require('twilio');
const { pool } = require('../models/db');
require('dotenv').config();

// Initialize Twilio
const twilioClient = twilio(
    process.env.TWILIO_ACCOUNT_SID,
    process.env.TWILIO_AUTH_TOKEN
);

// Initialize Nodemailer
const transporter = nodemailer.createTransport({
    service: 'gmail', // or your preferred service
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS,
    },
});

class NotificationService {
    /**
     * Log notification to PostgreSQL
     */
    async logNotification(userId, type, message, status, errorDetails = null) {
        try {
            await pool.query(
                'INSERT INTO notification_logs (user_id, type, message, status, error_details) VALUES ($1, $2, $3, $4, $5)',
                [userId, type, message, status, errorDetails]
            );
        } catch (err) {
            console.error('Failed to log notification:', err);
        }
    }

    /**
     * Send Email
     */
    async sendEmail(userId, to, subject, text) {
        try {
            await transporter.sendMail({
                from: process.env.EMAIL_USER,
                to,
                subject,
                text,
            });
            await this.logNotification(userId, 'email', text, 'sent');
            return { success: true };
        } catch (error) {
            await this.logNotification(userId, 'email', text, 'failed', error.message);
            console.error('Email Error:', error);
            return { success: false, error: error.message };
        }
    }

    /**
     * Send WhatsApp or SMS based on preference
     */
    async sendMobileNotification(userId, phone, message, useWhatsApp = false) {
        const type = useWhatsApp ? 'whatsapp' : 'sms';
        const from = useWhatsApp
            ? `whatsapp:${process.env.TWILIO_WHATSAPP_NUMBER}`
            : process.env.TWILIO_PHONE_NUMBER;
        const to = useWhatsApp ? `whatsapp:${phone}` : phone;

        try {
            await twilioClient.messages.create({
                body: message,
                from,
                to,
            });

            await this.logNotification(userId, type, message, 'sent');
            return { success: true, type };
        } catch (error) {
            await this.logNotification(userId, type, message, 'failed', error.message);
            console.error(`${type.toUpperCase()} Error:`, error);
            return { success: false, type, error: error.message };
        }
    }
}

module.exports = new NotificationService();
