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
            message: 'Enquiry details stored successfully',
            enquiryId
        });
    } catch (err) {
        console.error('Error in submitEnquiry:', err.message);
        res.status(500).send('Server error');
    }
};

const getAllEnquiries = async (req, res) => {
    try {
        const result = await pool.query('SELECT e.*, u.name, u.email FROM enquiries e JOIN users u ON e.user_id = u.id ORDER BY e.created_at DESC');
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getEnquiryById = async (req, res) => {
    try {
        const result = await pool.query('SELECT e.*, u.name, u.email FROM enquiries e JOIN users u ON e.user_id = u.id WHERE e.id = $1', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'Enquiry not found' });
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const deleteEnquiryById = async (req, res) => {
    try {
        const result = await pool.query('DELETE FROM enquiries WHERE id = $1 RETURNING *', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'Enquiry not found' });
        res.json({ message: 'Enquiry deleted successfully' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const updateEnquiryById = async (req, res) => {
    try {
        const { id } = req.params;
        const { name, email, mobile, course } = req.body;

        const updated = await pool.query(
            `UPDATE enquiries 
             SET name=$1, email=$2, mobile=$3, course=$4 
             WHERE id=$5 RETURNING *`,
            [name, email, mobile, course, id]
        );

        if (updated.rows.length === 0) {
            return res.status(404).json({ message: 'Enquiry not found' });
        }

        res.json({
            message: 'Enquiry updated successfully',
            data: updated.rows[0]
        });

    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
};

module.exports = {
    submitEnquiry,
    getAllEnquiries,
    getEnquiryById,
    deleteEnquiryById,
    updateEnquiryById
};
