const express = require('express');
const mongoose = require('mongoose');
const dotenv = require('dotenv');
const cors = require('cors');

// Routes
const authRoutes = require('./routes/auth.routes');
const appointmentRoutes = require('./routes/appointment.routes');
const prescriptionRoutes = require('./routes/prescription.routes');
const { verifyToken } = require('./utils/jwt');

dotenv.config();

const app = express();

// 🛡️ Middleware
app.use(cors());
app.use(express.json());
app.use('/upload', express.static('./upload')); // Serve uploaded files

// 📦 Public routes
app.use('/api/auth', authRoutes);

// 🔐 Protected routes
app.use('/api/appointments', verifyToken, appointmentRoutes);
app.use('/api/prescriptions', verifyToken, prescriptionRoutes);

// 🔗 MongoDB Connection + Server Start
mongoose.connect(process.env.MONGO_URI)
    .then(() => {
        console.log('✅ MongoDB connected');

        // FORCE DROP THE PROBLEMATIC INDEX
        mongoose.connection.db.collection('users').dropIndex("clientCode_1")
            .then(() => console.log("✅ Successfully dropped the old problematic index"))
            .catch(err => console.log("Index might not exist or already dropped"));

        app.listen(process.env.PORT, () => {
            console.log(`🚀 Server running on port ${process.env.PORT}`);
        });

        mongoose.connection.once('open', async () => {
            console.log('MongoDB connected successfully');

            try {
                // Fix the clientCode index
                const db = mongoose.connection.db;

                // Check if the index exists before trying to drop it
                const indexes = await db.collection('users').indexes();
                const hasClientCodeIndex = indexes.some(index => index.name === 'clientCode_1');

                if (hasClientCodeIndex) {
                    // Drop the existing index causing the duplicate key errors
                    await db.collection('users').dropIndex('clientCode_1');
                    console.log('Dropped existing clientCode index');
                }

                // Create new partial index that only enforces uniqueness for clients
                await db.collection('users').createIndex(
                    { clientCode: 1 },
                    {
                        unique: true,
                        partialFilterExpression: { role: "client" }
                    }
                );
                console.log('Created new partial index for clientCode');
            } catch (error) {
                console.error('Error fixing MongoDB index:', error);
            }
        });
    })
    .catch((err) => console.error('❌ MongoDB Error:', err));

