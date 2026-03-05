const express = require('express');
const router = express.Router();
const controller = require('../controllers/clientController');
const authMiddleware = require('../middleware/authMiddleware');

router.post('/create', authMiddleware, controller.createClient);
router.get('/all', authMiddleware, controller.getAllClients);
router.get('/id/:id', authMiddleware, controller.getClientById);
router.put('/id/:id', authMiddleware, controller.updateClientById);
router.delete('/id/:id', authMiddleware, controller.deleteClientById);

module.exports = router;
