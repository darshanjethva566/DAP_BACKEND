const User = require('../models/User');
const bcrypt = require('bcryptjs');
const { generateToken } = require('../utils/jwt');

// Register
exports.register = async (req, res) => {
    try {
        const { name, email, password, role, phone, clientCode, clientBusinessName, themeColor } = req.body;

        const existingUser = await User.findOne({ $or: [{ email }, { phone }] });
        if (existingUser) {
            return res.json({ status: false, data: null, message: 'User with this email or phone already exists' });
        }

        // Add client code validation
        if (role === 'client') {
            // Check if client code already exists for another client
            const existingClientCode = await User.findOne({ clientCode, role: 'client' });
            if (existingClientCode) {
                return res.json({ status: false, data: null, message: 'This client code is already taken. Please choose another one.' });
            }
        } else if (role === 'user' && clientCode) {
            // Check if the client code exists in any client record
            const clientExists = await User.findOne({ clientCode, role: 'client' });
            if (!clientExists) {
                return res.json({ status: false, data: null, message: 'Invalid client code. No business found with this code.' });
            }
        }

        const logoUrl = req.file ? req.file.filename : null;

        const user = new User({
            name,
            email,
            phone,
            password,
            role,
            clientCode,
            clientBusinessName,
            themeColor,
            logoUrl,
        });

        await user.save();
        const token = generateToken({ id: user._id, role: user.role });
        res.json({ status: true, message: 'User registered successfully', data: user, token: token });
    } catch (err) {
        console.log("bhai aayaj error aave chhe ", err)
        res.json({ status: false, data: null, message: err.message });
    }
};

// Login
exports.login = async (req, res) => {
    try {
        const { email, password } = req.body;

        const user = await User.findOne({ email });
        if (!user) return res.json({ status: false, message: 'User not found', data: null });

        const isMatch = bcrypt.compareSync(password, user.password);
        if (!isMatch) return res.status(401).json({ status: false, message: 'Invalid credentials', data: null });

        const token = generateToken({ id: user._id, role: user.role });

        res.json({ status: true, message: "Login successfully", token, user });
    } catch (err) {
        res.json({ status: false, message: err.message, data: null });
    }
};

// Toggle Duty Status (for client only)
exports.toggleDutyStatus = async (req, res) => {
    try {
        const clientId = req.user.id;
        const { isOnDuty } = req.body;

        const client = await User.findByIdAndUpdate(
            clientId,
            { isOnDuty },
            { new: true }
        );

        if (!client || client.role !== 'client') {
            return res.json({ status: false, message: 'Client not found', data: null });
        }

        return res.json({
            status: true,
            message: `Client is now ${isOnDuty ? 'on duty' : 'off duty'}`,
            data: client
        });
    } catch (err) {
        return res.status(500).json({ status: false, message: err.message, data: null });
    }
};

// Get all users associated with a client
exports.getUsersByClient = async (req, res) => {
    try {
        const clientId = req.user.id;
        console.log(`Fetching users for client ID: ${clientId}`);

        // First, verify the user is a client
        const client = await User.findById(clientId);
        if (!client) {
            console.log(`No client found with ID: ${clientId}`);
            return res.status(403).json({
                status: false,
                message: 'Client not found',
                data: null
            });
        }

        if (client.role !== 'client') {
            console.log(`User with ID ${clientId} tried to access client users but has role: ${client.role}`);
            return res.status(403).json({
                status: false,
                message: 'Only clients can access their users list',
                data: null
            });
        }

        // Get the client code for this client
        const { clientCode } = client;
        console.log(`Found client with code: ${clientCode}`);

        // Find all users associated with this client code
        const users = await User.find({
            clientCode: clientCode,
            role: 'user'
        }).select('-password'); // Don't send passwords

        console.log(`Found ${users.length} users for client code: ${clientCode}`);

        return res.json({
            status: true,
            message: 'Users fetched successfully',
            data: users
        });
    } catch (err) {
        console.error('Error in getUsersByClient:', err);
        return res.status(500).json({
            status: false,
            message: err.message,
            data: null
        });
    }
};

// Get client by clientCode
exports.getClientByCode = async (req, res) => {
    const { clientCode } = req.params;
    const client = await User.findOne({ clientCode, role: 'client' });
    if (!client) {
        return res.status(404).json({ status: false, message: 'Client not found', data: null });
    }
    res.json({ status: true, data: client });
};

// Update user profile
exports.updateProfile = async (req, res) => {
    try {
        const userId = req.user.id;
        const userData = req.body;

        // Remove sensitive fields that shouldn't be updated directly
        delete userData.password;
        delete userData.role;

        // Handle logo upload
        if (req.file) {
            userData.logoUrl = req.file.filename;
        }

        // Update user
        const updatedUser = await User.findByIdAndUpdate(
            userId,
            userData,
            { new: true, runValidators: true }
        ).select('-password');

        if (!updatedUser) {
            return res.status(404).json({
                status: false,
                message: 'User not found',
                data: null
            });
        }

        return res.json({
            status: true,
            message: 'Profile updated successfully',
            data: updatedUser
        });
    } catch (err) {
        console.error('Error updating profile:', err);
        return res.status(500).json({
            status: false,
            message: err.message,
            data: null
        });
    }
};
