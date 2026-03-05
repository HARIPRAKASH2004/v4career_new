const express = require('express');
const router = express.Router();
const { getAllUsers, getUserById, updateUserById, deleteUserById } = require('../controllers/userManagementController');
const authMiddleware = require('../middleware/authMiddleware');

router.get('/all', authMiddleware, getAllUsers);
router.get('/id/:id', authMiddleware, getUserById);
router.put('/id/:id', authMiddleware, updateUserById);
router.delete('/id/:id', authMiddleware, deleteUserById);

module.exports = router;
