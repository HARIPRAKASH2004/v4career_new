const dataService = require('../services/dataService');

// General handler for creating data in any collection (table)
const createData = async (req, res) => {
    try {
        const { collectionName } = req.params;
        const data = req.body;
        // Map collectionName to table name if necessary, or use as is
        // Assuming collectionName corresponds to table names
        const result = await dataService.addData(collectionName, data);
        res.status(201).json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

// General handler for getting data from any collection (table)
const getData = async (req, res) => {
    try {
        const { collectionName } = req.params;
        // Basic query parameters can be passed for filtering
        const filters = req.query;
        const result = await dataService.getData(collectionName, filters);
        res.status(200).json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

// General handler for getting a single document by ID
const getDocument = async (req, res) => {
    try {
        const { collectionName, id } = req.params;
        const result = await dataService.getDocumentById(collectionName, id);
        if (!result) {
            return res.status(404).json({ message: 'Document not found' });
        }
        res.status(200).json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

// General handler for updating a document
const updateDocument = async (req, res) => {
    try {
        const { collectionName, id } = req.params;
        const data = req.body;
        const result = await dataService.updateDocument(collectionName, id, data);
        if (!result) {
            return res.status(404).json({ message: 'Document not found' });
        }
        res.status(200).json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

// General handler for deleting a document
const deleteDocument = async (req, res) => {
    try {
        const { collectionName, id } = req.params;
        const result = await dataService.deleteDocument(collectionName, id);
        res.status(200).json(result);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
};

module.exports = {
    createData,
    getData,
    getDocument,
    updateDocument,
    deleteDocument
};
