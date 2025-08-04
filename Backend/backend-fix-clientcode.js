// BACKEND FIX FOR CLIENT CODE ISSUE

// ===== 1. UPDATE YOUR USER MODEL =====
// user.model.js

const mongoose = require('mongoose');
const bcrypt = require('bcrypt');

const userSchema = new mongoose.Schema({
    name: {
        type: String,
        required: true
    },
    email: {
        type: String,
        required: true,
        unique: true
    },
    password: {
        type: String,
        required: true
    },
    phone: {
        type: String
    },
    role: {
        type: String,
        enum: ['client', 'user'],
        required: true
    },
    clientCode: {
        type: String,
        required: true
        // Note: We do NOT add unique: true here anymore
    },
    clientBusinessName: {
        type: String,
        // Only required for clients
        required: function () {
            return this.role === 'client';
        }
    },
    themeColor: {
        type: String
    },
    logoUrl: {
        type: String
    },
    // Other fields...
}, {
    timestamps: true
});

// Add partial index for clientCode to be unique only for clients
userSchema.index(
    { clientCode: 1 },
    {
        unique: true,
        partialFilterExpression: { role: 'client' },
        name: 'unique_client_code_for_clients'
    }
);

// Password hashing middleware
userSchema.pre('save', async function (next) {
    if (!this.isModified('password')) return next();
    try {
        const salt = await bcrypt.genSalt(10);
        this.password = await bcrypt.hash(this.password, salt);
        next();
    } catch (error) {
        next(error);
    }
});

// Compare password method
userSchema.methods.comparePassword = async function (candidatePassword) {
    return bcrypt.compare(candidatePassword, this.password);
};

const User = mongoose.model('User', userSchema);

module.exports = User;

// ===== 2. UPDATE YOUR AUTH CONTROLLER =====
// auth.controller.js

exports.register = async (req, res) => {
    try {
        const { name, email, password, role, phone, clientCode, clientBusinessName, themeColor } = req.body;

        // Check if email or phone is already in use
        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.json({
                status: false,
                data: null,
                message: 'User with this email already exists'
            });
        }

        if (phone) {
            const existingPhoneUser = await User.findOne({ phone });
            if (existingPhoneUser) {
                return res.json({
                    status: false,
                    data: null,
                    message: 'User with this phone number already exists'
                });
            }
        }

        // Process based on role
        if (role === 'client') {
            // CLIENT REGISTRATION 

            let finalClientCode = clientCode;

            // If client didn't provide a code, auto-generate one
            if (!finalClientCode) {
                // Generate a unique code with prefix and random string
                finalClientCode = 'BIZ-' + Math.random().toString(36).substring(2, 8).toUpperCase();

                // Ensure generated code is unique
                let codeExists = true;
                let attempts = 0;

                while (codeExists && attempts < 5) {
                    attempts++;
                    const existingCode = await User.findOne({
                        clientCode: finalClientCode,
                        role: 'client'
                    });

                    if (!existingCode) {
                        codeExists = false;
                    } else {
                        finalClientCode = 'BIZ-' + Math.random().toString(36).substring(2, 8).toUpperCase();
                    }
                }
            } else {
                // If client provided a code, check if it's already taken by another client
                const clientWithCode = await User.findOne({
                    clientCode: finalClientCode,
                    role: 'client'
                });

                if (clientWithCode) {
                    return res.json({
                        status: false,
                        data: null,
                        message: 'This client code is already in use. Please try a different one.'
                    });
                }
            }

            // Handle logo file if uploaded
            const logoUrl = req.file ? req.file.filename : null;

            // Create new client user
            const client = new User({
                name,
                email,
                password,
                phone,
                role: 'client',
                clientCode: finalClientCode,
                clientBusinessName: clientBusinessName || name + "'s Business", // Default if not provided
                themeColor: themeColor || '#3366FF', // Default color
                logoUrl,
            });

            await client.save();

            // Generate token
            const token = generateToken({ id: client._id, role: client.role });

            res.json({
                status: true,
                message: 'Client registered successfully',
                data: client,
                token: token
            });

        } else {
            // USER REGISTRATION

            // Require clientCode for users
            if (!clientCode) {
                return res.json({
                    status: false,
                    data: null,
                    message: 'Client code is required for user registration'
                });
            }

            // Verify the clientCode exists for a client
            const associatedClient = await User.findOne({
                clientCode: clientCode,
                role: 'client'
            });

            if (!associatedClient) {
                return res.json({
                    status: false,
                    data: null,
                    message: 'The client code you entered does not exist. Please check with the business owner.'
                });
            }

            // Create new regular user
            const user = new User({
                name,
                email,
                password,
                phone,
                role: 'user',
                clientCode, // Store the client's code to associate this user with the client
                // No need for client-specific fields
            });

            await user.save();

            // Generate token
            const token = generateToken({ id: user._id, role: user.role });

            res.json({
                status: true,
                message: 'User registered successfully',
                data: user,
                token: token
            });
        }
    } catch (err) {
        // Better error handling
        console.error('Registration error:', err);

        // Check for duplicate key error
        if (err.code === 11000) {
            // MongoDB error codes: 11000 is duplicate key error
            let errorMessage = 'A user with this information already exists.';

            if (err.keyPattern && err.keyPattern.email) {
                errorMessage = 'A user with this email already exists.';
            } else if (err.keyPattern && err.keyPattern.clientCode && err.keyValue) {
                errorMessage = `The client code "${err.keyValue.clientCode}" is already taken.`;
            }

            return res.json({
                status: false,
                data: null,
                message: errorMessage
            });
        }

        res.json({
            status: false,
            data: null,
            message: err.message || 'An error occurred during registration'
        });
    }
};

// Add client code checking endpoint
exports.checkClientCode = async (req, res) => {
    try {
        const { clientCode } = req.params;

        // Validate input
        if (!clientCode || clientCode.length < 3) {
            return res.json({
                status: false,
                data: null,
                message: 'Client code must be at least 3 characters long'
            });
        }

        // Find the client with this code
        const client = await User.findOne({
            clientCode: clientCode,
            role: 'client'
        });

        if (client) {
            return res.json({
                status: true,
                data: {
                    clientBusinessName: client.clientBusinessName,
                    exists: true
                },
                message: 'Client code is valid'
            });
        } else {
            return res.json({
                status: false,
                data: {
                    exists: false
                },
                message: 'Client code not found'
            });
        }
    } catch (err) {
        console.error('Client code check error:', err);
        res.json({
            status: false,
            data: null,
            message: err.message || 'An error occurred while checking client code'
        });
    }
};

// ===== 3. ADD THESE ROUTES TO YOUR ROUTER =====
// auth.routes.js

const express = require('express');
const router = express.Router();
const authController = require('../controllers/auth.controller');
const multer = require('multer');
const path = require('path');

// Configure storage for logo uploads
const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'uploads/logos/');
    },
    filename: function (req, file, cb) {
        cb(null, `logo-${Date.now()}${path.extname(file.originalname)}`);
    }
});

const upload = multer({
    storage: storage,
    limits: { fileSize: 5 * 1024 * 1024 }, // 5MB limit
    fileFilter: function (req, file, cb) {
        // Accept images only
        if (!file.originalname.match(/\.(jpg|jpeg|png|gif)$/)) {
            return cb(new Error('Only image files are allowed!'), false);
        }
        cb(null, true);
    }
});

// Registration route with file upload
router.post('/register', upload.single('logo'), authController.register);

// Login route
router.post('/login', authController.login);

// Client code verification route
router.get('/check-client-code/:clientCode', authController.checkClientCode);

module.exports = router;

// ===== 4. MONGODB DIRECT COMMANDS (if you need to fix existing data) =====
// Run these in MongoDB shell or Compass

// 1. First, remove the existing unique index on clientCode if it exists
// db.users.dropIndex("clientCode_1");

// 2. Create new partial index that's only unique for clients
// db.users.createIndex(
//   { clientCode: 1 }, 
//   { 
//     unique: true, 
//     partialFilterExpression: { role: "client" },
//     name: "unique_client_code_for_clients"
//   }
// ); 