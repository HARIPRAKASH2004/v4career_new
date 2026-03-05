const { pool } = require('../models/db');

const bookSchedule = async (req, res) => {
    const { dates, time_slot } = req.body;
    const userId = req.user.id;
    if (!dates || !time_slot) return res.status(400).json({ message: 'Dates and slot are required' });

    try {
        const result = await pool.query(
            'INSERT INTO schedules (user_id, dates, time_slot) VALUES ($1, $2, $3) RETURNING *',
            [userId, dates, time_slot]
        );
        res.status(201).json({ message: 'Schedules booked successfully', schedule: result.rows[0] });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getMySchedules = async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM schedules WHERE user_id = $1 ORDER BY created_at DESC', [req.user.id]);
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getAllSchedules = async (req, res) => {
    try {
        const result = await pool.query('SELECT s.*, u.name as user_name FROM schedules s JOIN users u ON s.user_id = u.id ORDER BY s.created_at DESC');
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getScheduleById = async (req, res) => {
    try {
        const result = await pool.query('SELECT s.*, u.name as user_name FROM schedules s JOIN users u ON s.user_id = u.id WHERE s.id = $1', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'Schedule not found' });
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const updateScheduleById = async (req, res) => {
    const { dates, time_slot, status } = req.body;
    try {
        const result = await pool.query(
            'UPDATE schedules SET dates=$1, time_slot=$2, status=$3 WHERE id=$4 RETURNING *',
            [dates, time_slot, status, req.params.id]
        );
        if (result.rows.length === 0) return res.status(404).json({ message: 'Schedule not found' });
        res.json(result.rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const deleteScheduleById = async (req, res) => {
    try {
        const result = await pool.query('DELETE FROM schedules WHERE id = $1 RETURNING *', [req.params.id]);
        if (result.rows.length === 0) return res.status(404).json({ message: 'Schedule not found' });
        res.json({ message: 'Schedule deleted successfully' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { bookSchedule, getMySchedules, getAllSchedules, getScheduleById, updateScheduleById, deleteScheduleById };
