const express = require('express');
const router = express.Router();
const { submitEnquiry, getAllEnquiries, getEnquiryById, deleteEnquiryById, updateEnquiryById } = require('../controllers/studentController');
const authMiddleware = require('../middleware/authMiddleware');
const { body } = require('express-validator');

router.post('/create', authMiddleware, submitEnquiry);
router.get('/all', authMiddleware, getAllEnquiries);
router.get('/', authMiddleware, getAllEnquiries);
router.get('/enquiries', authMiddleware, getAllEnquiries);
router.get('/enquiry/:id', authMiddleware, getEnquiryById);
router.put('/enquiry/:id', authMiddleware, updateEnquiryById);
router.delete('/enquiry/:id', authMiddleware, deleteEnquiryById);
router.get('/', (req, res) => {
    res.json({ message: "Student route working 🚀" });
});

module.exports = router;

