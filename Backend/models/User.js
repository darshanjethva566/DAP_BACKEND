const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
// Client registration fields


const userSchema = new mongoose.Schema({
    name: String,
    email: { type: String, unique: true },
    phone: String,

    clinicStartTime: { type: String }, // e.g., "10:00 AM"
    appointmentDuration: { type: Number, default: 30 },
    isOnDuty: { type: Boolean, default: false },

    password: String,

    role: { type: String, enum: ['client', 'user'], required: true },

    clientCode: { type: String }, // Replaces doctorCode
    clientBusinessName: String,                // Replaces clinicName
    logoUrl: String,
    themeColor: String,

    appointmentLimit: { type: Number, default: 10 },
}, { timestamps: true });

// Add right after the schema definition, before the pre-save hooks
userSchema.index(
    { clientCode: 1 },
    {
        unique: true,
        partialFilterExpression: { role: "client" }
    }
);

// Password hashing
userSchema.pre('save', function (next) {
    try {
        if (!this.isModified('password')) return next();
        const salt = bcrypt.genSaltSync(10);
        this.password = bcrypt.hashSync(this.password, salt);
        next();
    } catch (e) {
        next(e);
    }
});

// Update timestamp & prevent _id overwrite
userSchema.pre(['update', 'findOneAndUpdate', 'updateOne'], function (next) {
    const data = this.getUpdate();
    if (data._id) delete data._id;

    if (data.$set) {
        data.$set.updatedAt = Date.now();
    } else {
        data.updatedAt = Date.now();
    }

    next();
});

// Compare password
userSchema.methods.comparePassword = function (pass) {
    return bcrypt.compareSync(pass, this.password);
};

module.exports = mongoose.model('User', userSchema);
