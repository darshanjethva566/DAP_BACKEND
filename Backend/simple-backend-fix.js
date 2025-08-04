// MINIMAL BACKEND FIX FOR CLIENT CODE ISSUE

// ===== 1. FIX MONGODB INDEX =====
// Run these commands in MongoDB shell/Compass:

// First, drop the existing index that's causing problems
db.users.dropIndex("clientCode_1");

// Then create a partial index that's only unique for clients
db.users.createIndex(
    { clientCode: 1 },
    {
        unique: true,
        partialFilterExpression: { role: "client" }
    }
);

// ===== 2. UPDATE THE REGISTER FUNCTION IN YOUR auth.controller.js =====

exports.register = async (req, res) => {
    try {
        const { name, email, password, role, phone, clientCode, clientBusinessName, themeColor } = req.body;

        // Check if email already exists
        const existingUser = await User.findOne({ email });
        if (existingUser) {
            return res.json({
                status: false,
                data: null,
                message: 'User with this email already exists'
            });
        }

        // Different logic based on role
        if (role === 'client') {
            // CLIENT REGISTRATION

            // Generate client code if not provided
            let finalClientCode = clientCode;
            if (!finalClientCode) {
                finalClientCode = 'BIZ-' + Math.random().toString(36).substring(2, 8).toUpperCase();
            }

            // Handle logo if uploaded
            const logoUrl = req.file ? req.file.filename : null;

            // Create client user
            const client = new User({
                name,
                email,
                password,
                phone,
                role: 'client',
                clientCode: finalClientCode,
                clientBusinessName: clientBusinessName || name + "'s Business",
                themeColor: themeColor || '#3366FF',
                logoUrl,
            });

            await client.save();

            const token = generateToken({ id: client._id, role: client.role });
            res.json({
                status: true,
                message: 'Client registered successfully',
                data: client,
                token
            });

        } else {
            // USER REGISTRATION

            // Verify client code exists
            if (!clientCode) {
                return res.json({
                    status: false,
                    data: null,
                    message: 'Client code is required for user registration'
                });
            }

            const client = await User.findOne({
                clientCode: clientCode,
                role: 'client'
            });

            if (!client) {
                return res.json({
                    status: false,
                    data: null,
                    message: 'Invalid client code. Please check with the business owner.'
                });
            }

            // Create user with reference to client
            const user = new User({
                name,
                email,
                password,
                phone,
                role: 'user',
                clientCode, // This is the key change - same clientCode as client
            });

            await user.save();

            const token = generateToken({ id: user._id, role: user.role });
            res.json({
                status: true,
                message: 'User registered successfully',
                data: user,
                token
            });
        }
    } catch (err) {
        console.error('Registration error:', err);

        // Better error messages
        if (err.code === 11000 && err.keyPattern && err.keyPattern.clientCode) {
            return res.json({
                status: false,
                data: null,
                message: 'This client code is already taken by another business'
            });
        }

        res.json({
            status: false,
            data: null,
            message: err.message || 'Registration failed'
        });
    }
}; 