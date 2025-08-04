const express = require('express');
const prescriptionRoutes = express.Router();

const upload = require('../middleware/upload');
const { addPrescription, getPrescriptionsByUserId } = require('../controllers/addPrescription');

// Client uploads prescription (text or image)
prescriptionRoutes.post('/add', upload.array('file'), addPrescription);

// Get prescriptions by logged-in user
prescriptionRoutes.get('/user', getPrescriptionsByUserId);

module.exports = prescriptionRoutes;
