const { pool } = require('../models/db');

const getAllUsers = async (req, res) => {
    try {
        const result = await pool.query('SELECT id, name, email, phone, role, is_verified, created_at FROM users ORDER BY created_at DESC');
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getUserById = async (req, res) => {
    try {
        const result = await pool.query('SELECT id, name, email, phone, role, is_verified, created_at, address FROM users WHERE id = $1', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'User not found' });
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const updateUserById = async (req, res) => {
    const { name, email, phone, role, is_verified, address } = req.body;
    try {
        const result = await pool.query(
            'UPDATE users SET name=$1, email=$2, phone=$3, role=$4, is_verified=$5, address=$6 WHERE id=$7 RETURNING id, name, email, role, is_verified',
            [name, email, phone, role, is_verified, address, req.params.id]
        );
        if (result.rows.length === 0) return res.status(404).json({ message: 'User not found' });
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const deleteUserById = async (req, res) => {
    try {
        const result = await pool.query('DELETE FROM users WHERE id = $1 RETURNING id', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'User not found' });
        res.json({ message: 'User deleted successfully' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { getAllUsers, getUserById, updateUserById, deleteUserById };
