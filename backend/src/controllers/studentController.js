const { pool } = require('../models/db');
const { sendEmail, sendWhatsApp } = require('../utils/notificationService');

const submitEnquiry = async (req, res) => {
    const enquiryData = req.body;
    const userId = req.user.id;

    try {
        // 1. Store the enquiry
        const result = await pool.query(
            'INSERT INTO enquiries (user_id, details) VALUES ($1, $2) RETURNING id, created_at',
            [userId, enquiryData]
        );
        const enquiryId = result.rows[0].id;

        // 2. Fetch user details for notification
        const userResult = await pool.query('SELECT name, email, phone FROM users WHERE id = $1', [userId]);
        const user = userResult.rows[0];

        if (user) {
            // 3. Format the message
            const detailsList = Object.entries(enquiryData)
                .map(([key, value]) => `• ${key}: ${value}`)
                .join('\n');

            const messageBody = `
Hello ${user.name},

Your enquiry with ID #${enquiryId} has been successfully submitted!

Details:
${detailsList}

Thank you for choosing V4Career.
Our team will contact you soon.
            `.trim();

            // 4. Send Notifications
            await sendEmail(user.email, `V4Career - Enquiry Confirmation #${enquiryId}`, messageBody);
            await sendWhatsApp(user.phone, `*V4Career Enquiry Confirmation*\n\nID: #${enquiryId}\n\n${detailsList}\n\nThank you for choosing V4Career!`);
        }

        res.json({
            message: 'Enquiry details stored successfully and shared via Email/WhatsApp',
            enquiryId
        });
    } catch (err) {
        console.error('Error in submitEnquiry:', err.message);
        res.status(500).send('Server error');
    }
};

module.exports = {
    submitEnquiry
};
