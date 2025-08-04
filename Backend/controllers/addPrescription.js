const Prescription = require('../models/Prescription');

// Add a new prescription
exports.addPrescription = async (req, res) => {
    try {
        const { userId, notes } = req.body;
        const fileUrl = req.files ? req.files.map(file => file.filename) : [];
        const clientId = req.user.id;

        const newPrescription = new Prescription({
            userId,
            clientId,
            notes,
            fileUrl,
        });

        await newPrescription.save();

        res.json({
            status: true,
            message: 'Prescription added successfully',
            newPrescription,
        });
    } catch (error) {
        console.error(error);
        res.json({ status: false, message: 'Failed to add prescription', data: null });
    }
};

// Get all prescriptions by user ID
exports.getPrescriptionsByUserId = async (req, res) => {
    try {
        const userId = req.user.id;

        const { startDate, endDate } = req.query;
        const filter = { userId };

        if (startDate || endDate) {
            filter.createdAt = {};
            if (startDate) filter.createdAt.$gte = new Date(startDate);
            if (endDate) filter.createdAt.$lte = new Date(endDate);
        }

        const prescriptions = await Prescription.find(filter).sort({ createdAt: -1 });

        console.log(`User ID:`, userId);
        res.json({
            status: true,
            message: 'Prescriptions fetched successfully',
            prescriptions,
        });
    } catch (error) {
        console.error(error);
        res.json({ status: false, data: null, message: 'Failed to fetch prescriptions' });
    }
};
