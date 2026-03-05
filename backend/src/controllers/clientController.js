const { pool } = require('../models/db');

const createClient = async (req, res) => {
    const { name, email, mobile, phone_no, whatsapp, location, website, remarks, notes } = req.body;
    try {
        const result = await pool.query(
            'INSERT INTO clients (name, email, mobile, phone_no, whatsapp, location, website, remarks, notes) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING *',
            [name, email, mobile, phone_no, whatsapp, location, website, remarks, notes]
        );
        res.status(201).json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getAllClients = async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM clients ORDER BY created_at DESC');
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getClientById = async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM clients WHERE id = $1', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'Client not found' });
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const updateClientById = async (req, res) => {
    const { name, email, mobile, phone_no, whatsapp, location, website, remarks, notes } = req.body;
    try {
        const result = await pool.query(
            'UPDATE clients SET name=$1, email=$2, mobile=$3, phone_no=$4, whatsapp=$5, location=$6, website=$7, remarks=$8, notes=$9 WHERE id=$10 RETURNING *',
            [name, email, mobile, phone_no, whatsapp, location, website, remarks, notes, req.params.id]
        );
        if (result.rows.length === 0) return res.status(404).json({ message: 'Client not found' });
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const deleteClientById = async (req, res) => {
    try {
        const result = await pool.query('DELETE FROM clients WHERE id = $1 RETURNING *', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'Client not found' });
        res.json({ message: 'Client deleted successfully' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { createClient, getAllClients, getClientById, updateClientById, deleteClientById };
