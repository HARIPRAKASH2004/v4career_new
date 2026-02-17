const express = require('express');
const router = express.Router();
const dataController = require('../controllers/dataController');

// Routes for generic data storage and retrieval
// Example usage: POST /api/data/users { "name": "John" }
//               GET /api/data/users?role=student
//               GET /api/data/users/123
router.post('/:collectionName', dataController.createData);
router.get('/:collectionName', dataController.getData);
router.get('/:collectionName/:id', dataController.getDocument);
router.put('/:collectionName/:id', dataController.updateDocument);
router.delete('/:collectionName/:id', dataController.deleteDocument);

module.exports = router;
