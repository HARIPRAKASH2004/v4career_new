const { pool } = require('../models/db');

// Whitelist of allowed tables to prevent SQL injection
const ALLOWED_TABLES = ['users', 'otps', 'enquiries', 'clients', 'schedules'];

const validateTable = (tableName) => {
    if (!ALLOWED_TABLES.includes(tableName)) {
        throw new Error(`Invalid table name: ${tableName}`);
    }
};

const addData = async (tableName, data) => {
    validateTable(tableName);
    const keys = Object.keys(data);
    const values = Object.values(data);

    if (keys.length === 0) {
        throw new Error('No data provided');
    }

    const placeholders = keys.map((_, i) => `$${i + 1}`).join(', ');
    const columns = keys.join(', ');

    const query = `INSERT INTO ${tableName} (${columns}) VALUES (${placeholders}) RETURNING *`;

    try {
        const result = await pool.query(query, values);
        return result.rows[0];
    } catch (error) {
        throw new Error('Error adding data: ' + error.message);
    }
};

const getData = async (tableName, filters = {}) => {
    validateTable(tableName);

    let query = `SELECT * FROM ${tableName}`;
    const values = [];
    const conditions = [];

    Object.keys(filters).forEach((key, index) => {
        conditions.push(`${key} = $${index + 1}`);
        values.push(filters[key]);
    });

    if (conditions.length > 0) {
        query += ' WHERE ' + conditions.join(' AND ');
    }

    try {
        const result = await pool.query(query, values);
        return result.rows;
    } catch (error) {
        throw new Error('Error getting data: ' + error.message);
    }
};

const getDocumentById = async (tableName, id) => {
    validateTable(tableName);

    const query = `SELECT * FROM ${tableName} WHERE id = $1`;

    try {
        const result = await pool.query(query, [id]);
        if (result.rows.length === 0) {
            return null;
        }
        return result.rows[0];
    } catch (error) {
        throw new Error('Error getting document: ' + error.message);
    }
};

const updateDocument = async (tableName, id, data) => {
    validateTable(tableName);

    const keys = Object.keys(data);
    const values = Object.values(data);

    if (keys.length === 0) {
        throw new Error('No data provided for update');
    }

    const setClause = keys.map((key, i) => `${key} = $${i + 2}`).join(', '); // $1 is id
    const query = `UPDATE ${tableName} SET ${setClause} WHERE id = $1 RETURNING *`;

    try {
        const result = await pool.query(query, [id, ...values]);
        if (result.rows.length === 0) {
            return null; // Document not found
        }
        return result.rows[0];
    } catch (error) {
        throw new Error('Error updating document: ' + error.message);
    }
};

const deleteDocument = async (tableName, id) => {
    validateTable(tableName);

    const query = `DELETE FROM ${tableName} WHERE id = $1 RETURNING id`;

    try {
        const result = await pool.query(query, [id]);
        if (result.rows.length === 0) {
            throw new Error('Document not found or already deleted');
        }
        return { id, deleted: true };
    } catch (error) {
        throw new Error('Error deleting document: ' + error.message);
    }
};

module.exports = {
    addData,
    getData,
    getDocumentById,
    updateDocument,
    deleteDocument
};
