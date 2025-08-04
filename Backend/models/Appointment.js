const mongoose = require('mongoose');

const appointmentSchema = new mongoose.Schema({
    clientId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' }, // Replaces doctorId
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },   // Replaces patientId

    status: {
        type: String,
        enum: ['pending', 'completed', 'cancelled', 'emergency'],
        default: 'pending'
    },
    date: Date,
    time: String,
    reason: String,
    notes: String,

    appointmentNumber: Number,
    estimatedTime: String,
    prescriptionUrl: String,

    createdAt: { type: Date },
    updatedAt: { type: Date },
});

// Auto set timestamps on save
appointmentSchema.pre('save', function (next) {
    const now = Date.now();
    this.createdAt = now;
    this.updatedAt = now;
    next();
});

// Auto update updatedAt on updates
appointmentSchema.pre(['update', 'updateOne', 'findOneAndUpdate'], function (next) {
    const update = this.getUpdate();
    if (update.$set) {
        update.$set.updatedAt = Date.now();
    } else {
        update.updatedAt = Date.now();
    }

    if (update._id) {
        delete update._id;
    }

    next();
});

module.exports = mongoose.model('Appointment', appointmentSchema);
