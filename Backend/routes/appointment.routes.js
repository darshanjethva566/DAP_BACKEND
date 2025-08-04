const express = require('express');
const router = express.Router();

const {
    createAppointment,
    getAppointmentsByDoctor,
    updateAppointmentStatus,
    deleteAppointment,
    setAppointmentLimit,
    getAppointmentsByPatient,
    getAvailableSlots,
} = require('../controllers/appointment.controller');
const upload = require('../middleware/upload');

router.patch('/set-limit', setAppointmentLimit);

// Create appointment
router.post('/create', upload.single('file'), createAppointment);

// Get appointments for a client (business)
router.get('/client', upload.none(), getAppointmentsByDoctor);

// Update appointment status
router.put('/update/:id', upload.none(), updateAppointmentStatus);

// Get appointments for a user (customer)
router.get('/user', upload.none(), getAppointmentsByPatient);

// Delete appointment
router.delete('/:id', upload.none(), deleteAppointment);

// Get available slots for a client and date
router.get('/available-slots', getAvailableSlots);

module.exports = router;
