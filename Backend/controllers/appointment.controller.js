const Appointment = require('../models/Appointment');
const User = require('../models/User');
const moment = require('moment');

// Create Appointment
exports.createAppointment = async (req, res) => {
    try {
        const { clientCode, date, reason, time } = req.body;
        const userId = req.user.id;
        const prescriptionUrl = req.file ? req.file.filename : null;

        // Find the client by client code
        const client = await User.findOne({ clientCode, role: 'client' });
        if (!client) {
            return res.status(404).json({ status: false, message: 'Client not found with this code', data: null });
        }

        const appointmentCount = await Appointment.countDocuments({
            clientId: client._id,
            date: new Date(date),
        });

        if (appointmentCount >= (client.appointmentLimit || 10)) {
            return res.status(400).json({
                status: false,
                message: 'Appointment limit reached for this client on this day',
                data: null,
            });
        }

        const appointmentNumber = appointmentCount + 1;

        const clinicStart = moment(client.businessStartTime || '9:00 AM', 'hh:mm A');
        const duration = client.appointmentDuration || 30;

        const estimatedTime = time || clinicStart
            .clone()
            .add((appointmentNumber - 1) * duration, 'minutes')
            .format('hh:mm A');

        const appointment = new Appointment({
            clientId: client._id,
            userId,
            date,
            time: estimatedTime,
            reason,
            prescriptionUrl,
            appointmentNumber,
            estimatedTime,
        });

        await appointment.save();

        res.json({
            status: true,
            message: 'Appointment created successfully',
            data: appointment,
        });
    } catch (err) {
        res.json({ status: false, message: err.message, data: null });
    }
};

// Set Appointment Limit
exports.setAppointmentLimit = async (req, res) => {
    try {
        const { limit } = req.body;
        const clientId = req.user.id;

        const client = await User.findByIdAndUpdate(clientId, { appointmentLimit: limit }, { new: true });

        if (!client) {
            return res.status(404).json({ status: false, message: 'Client not found' });
        }

        res.json({
            status: true,
            message: 'Appointment limit updated',
            data: client
        });
    } catch (err) {
        res.status(500).json({ status: false, message: err.message });
    }
};

// Get Appointments by Client (Doctor)
exports.getAppointmentsByClient = async (req, res) => {
    try {
        const { status, date } = req.query;
        const clientId = req.user.id;

        // Make sure the user is a client
        const client = await User.findOne({ _id: clientId, role: 'client' });
        if (!client) {
            return res.status(403).json({ status: false, message: 'Unauthorized access', data: null });
        }

        const filter = { clientId };

        if (status) filter.status = status;
        if (date) {
            const selectedDate = new Date(date);
            const nextDate = new Date(date);
            nextDate.setDate(selectedDate.getDate() + 1);

            filter.date = {
                $gte: selectedDate,
                $lt: nextDate
            };
        }

        const appointments = await Appointment.find(filter)
            .populate('userId', 'name email phone')
            .sort({ date: -1, time: 1 });

        res.json({
            status: true,
            message: "Appointments fetched successfully",
            data: appointments
        });
    } catch (err) {
        res.status(500).json({ status: false, message: err.message, data: null });
    }
};

// Get Appointments by User (Patient)
exports.getAppointmentsByUser = async (req, res) => {
    try {
        const { status, date } = req.query;
        const userId = req.user.id;

        // Make sure the user is a regular user
        const user = await User.findOne({ _id: userId, role: 'user' });
        if (!user) {
            return res.status(403).json({ status: false, message: 'Unauthorized access', data: null });
        }

        const filter = { userId };

        if (status) filter.status = status;

        if (date) {
            const selectedDate = new Date(date);
            const nextDate = new Date(date);
            nextDate.setDate(selectedDate.getDate() + 1);

            filter.date = {
                $gte: selectedDate,
                $lt: nextDate
            };
        }

        const appointments = await Appointment.find(filter)
            .populate({
                path: 'clientId',
                select: 'name email phone clientBusinessName logoUrl themeColor'
            })
            .sort({ date: -1, time: 1 });

        res.json({
            status: true,
            message: 'Appointments fetched successfully',
            data: appointments,
        });
    } catch (err) {
        res.status(500).json({ status: false, message: err.message, data: null });
    }
};

// Update Appointment Status
exports.updateAppointmentStatus = async (req, res) => {
    try {
        const { status, notes, date, time, reason } = req.body;
        const { id } = req.params;
        const userId = req.user.id;
        const prescriptionUrl = req.file ? req.file.filename : undefined;

        // Find the appointment
        const appointment = await Appointment.findById(id);
        if (!appointment) {
            return res.status(404).json({ status: false, message: 'Appointment not found', data: null });
        }

        // Security check - ensure user is editing their own appointment
        const user = await User.findById(userId);

        if (user.role === 'client') {
            // Client can update any status
            if (!appointment.clientId.equals(userId)) {
                return res.status(403).json({ status: false, message: 'You can only update appointments for your business', data: null });
            }
        } else {
            // Regular users can update their own appointments
            if (!appointment.userId.equals(userId)) {
                return res.status(403).json({ status: false, message: 'You can only update your own appointments', data: null });
            }

            // Allow users to edit their appointment details, not just cancel
        }

        // Prepare update data
        const updateData = {};

        // Only update provided fields
        if (status) updateData.status = status;
        if (notes) updateData.notes = notes;
        if (prescriptionUrl) updateData.prescriptionUrl = prescriptionUrl;

        // Allow editing appointment details (new functionality)
        if (date) updateData.date = date;
        if (time) updateData.time = time;
        if (reason) updateData.reason = reason;

        const updated = await Appointment.findByIdAndUpdate(id, updateData, { new: true })
            .populate('userId', 'name email phone')
            .populate('clientId', 'name clientBusinessName');

        res.json({
            status: true,
            message: 'Appointment updated successfully',
            data: updated
        });
    } catch (err) {
        res.status(400).json({ status: false, message: err.message, data: null });
    }
};

// Delete Appointment
exports.deleteAppointment = async (req, res) => {
    try {
        const { id } = req.params;
        const userId = req.user.id;

        // Find the appointment
        const appointment = await Appointment.findById(id);
        if (!appointment) {
            return res.status(404).json({ status: false, message: 'Appointment not found', data: null });
        }

        // Security check - only client or the user who created it can delete
        const user = await User.findById(userId);

        if (user.role === 'client') {
            // Client can delete appointments for their business
            if (!appointment.clientId.equals(userId)) {
                return res.status(403).json({ status: false, message: 'You can only delete appointments for your business', data: null });
            }
        } else {
            // Users can only delete their own appointments
            if (!appointment.userId.equals(userId)) {
                return res.status(403).json({ status: false, message: 'You can only delete your own appointments', data: null });
            }
        }

        const deleted = await Appointment.findByIdAndDelete(id);

        res.json({ status: true, message: 'Appointment deleted successfully', data: null });
    } catch (err) {
        res.status(500).json({ status: false, message: err.message, data: null });
    }
};

// Aliases to match route imports
exports.getAppointmentsByDoctor = exports.getAppointmentsByClient;
exports.getAppointmentsByPatient = exports.getAppointmentsByUser;

// Get available slots for a client and date
exports.getAvailableSlots = async (req, res) => {
    try {
        const { clientId, date } = req.query;
        if (!clientId || !date) {
            return res.status(400).json({ status: false, message: 'clientId and date are required', data: null });
        }

        // Find the client
        const client = await User.findOne({ _id: clientId, role: 'client' });
        if (!client) {
            return res.status(404).json({ status: false, message: 'Client not found', data: null });
        }

        // Get all appointments for this client and date
        const appointments = await Appointment.find({
            clientId: clientId,
            date: new Date(date)
        });

        // Get the daily limit and duration
        const dailyLimit = client.appointmentLimit || 10;
        const duration = client.appointmentDuration || 30;
        const businessStart = client.businessStartTime || '9:00 AM';
        const businessEnd = client.businessEndTime || '6:00 PM';

        // Generate all possible slots for the day using the dynamic duration
        let slots = [];
        let current = moment(businessStart, 'hh:mm A');
        const end = moment(businessEnd, 'hh:mm A');
        while (current.isBefore(end)) {
            slots.push(current.format('h:mm A'));
            current = current.clone().add(duration, 'minutes');
        }

        // Remove already booked slots
        const bookedTimes = appointments.map(a => a.time);
        slots = slots.filter(slot => !bookedTimes.includes(slot));

        // If daily limit reached, return empty
        if (appointments.length >= dailyLimit) {
            return res.json({ status: true, data: [], message: 'All slots booked for the day' });
        }

        return res.json({ status: true, data: slots, message: 'Available slots fetched' });
    } catch (err) {
        res.status(500).json({ status: false, message: err.message, data: null });
    }
};
