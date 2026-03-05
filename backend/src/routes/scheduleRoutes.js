const express = require('express');
const router = express.Router();
const controller = require('../controllers/scheduleController');
const authMiddleware = require('../middleware/authMiddleware');

router.post('/book', authMiddleware, controller.bookSchedule);
router.get('/my-schedules', authMiddleware, controller.getMySchedules);
router.get('/all', authMiddleware, controller.getAllSchedules);
router.get('/id/:id', authMiddleware, controller.getScheduleById);
router.put('/id/:id', authMiddleware, controller.updateScheduleById);
router.delete('/id/:id', authMiddleware, controller.deleteScheduleById);

module.exports = router;
