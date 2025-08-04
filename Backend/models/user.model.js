const mongoose = require('mongoose');
const bcrypt = require('bcrypt');

const userSchema = new mongoose.Schema({
    name: {
        type: String,
        required: true,
    },
    email: {
        type: String,
        required: true,
    },
    phone: {
        type: String,
        required: true,
    },
    password: {
        type: String,
        required: true,
    },
    role: {
        type: String,
        enum: ['user', 'client', 'admin'],
        default: 'user',
    },
    clientCode: {
        type: String,
        // Removed unique constraint from here
    },
    clientBusinessName: {
        type: String,
    },
    themeColor: {
        type: String,
    },
    logoUrl: {
        type: String,
    },
    // Add any other fields your user model needs
}, {
    timestamps: true,
});

// Create a partial index that only applies uniqueness to client records
userSchema.index(
    { clientCode: 1 },
    {
        unique: true,
        partialFilterExpression: { role: "client" }
    }
);

// Add password hashing pre-save hook if you have one
userSchema.pre('save', async function (next) {
    if (this.isModified('password')) {
        this.password = await bcrypt.hash(this.password, 10);
    }
    next();
});

// Add any methods your schema needs
userSchema.methods.comparePassword = async function (password) {
    return await bcrypt.compare(password, this.password);
};

module.exports = mongoose.model('User', userSchema); 