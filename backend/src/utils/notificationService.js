const nodemailer = require('nodemailer');
const twilio = require('twilio');
require('dotenv').config();

const transporter = nodemailer.createTransport({
    service: process.env.EMAIL_SERVICE,
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS,
    },
});

const twilioClient = twilio(process.env.TWILIO_ACCOUNT_SID, process.env.TWILIO_AUTH_TOKEN);

const sendEmail = async (to, subject, text) => {
    try {
        await transporter.sendMail({
            from: process.env.EMAIL_USER,
            to,
            subject,
            text,
        });
        console.log(`Email sent to ${to}`);
    } catch (err) {
        console.error('Error sending email:', err);
    }
};

const sendWhatsApp = async (to, body) => {
    try {
        if (!process.env.TWILIO_ACCOUNT_SID || process.env.TWILIO_ACCOUNT_SID.includes('your_')) {
            console.log('Twilio SID not configured, skipping WhatsApp.');
            return;
        }

        // Format number for WhatsApp (ensure it starts with + and has country code)
        let formattedTo = to.trim();
        if (!formattedTo.startsWith('+')) {
            // Default to India (+91) if it's a 10-digit number, otherwise just prepend +
            if (formattedTo.length === 10) {
                formattedTo = `+91${formattedTo}`;
            } else {
                formattedTo = `+${formattedTo}`;
            }
        }

        await twilioClient.messages.create({
            from: `whatsapp:${process.env.TWILIO_PHONE_NUMBER}`,
            to: `whatsapp:${formattedTo}`,
            body,
        });
        console.log(`WhatsApp sent to ${formattedTo}`);
    } catch (err) {
        console.error('Error sending WhatsApp:', err);
    }
};

const generateOtp = () => {
    return Math.floor(100000 + Math.random() * 900000).toString();
};

module.exports = {
    sendEmail,
    sendWhatsApp,
    generateOtp
};
