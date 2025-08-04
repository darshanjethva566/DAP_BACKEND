const mongoose = require('mongoose');

const prescriptionSchema = new mongoose.Schema({
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },   // Replaces patientId
    clientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' }, // Replaces doctorId

    notes: String,
    fileUrl: [String]
}, { timestamps: true });

module.exports = mongoose.model('Prescription', prescriptionSchema);
