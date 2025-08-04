const jwt = require('jsonwebtoken');

exports.generateToken = (payload) => {
    return jwt.sign(payload, process.env.JWT_SECRET, {
        expiresIn: '7d',
    });
};



exports.verifyToken = (req, res, next) => {
    const token = req.headers.authorization?.split(' ')[1]; // Expecting: Bearer <token>

    if (!token) return res.status(401).json({ message: 'Access Denied. No Token Provided.' });

    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.user = decoded; // Add user info to req object
        next();
    } catch (err) {
        return res.status(403).json({ message: 'Invalid or Expired Token' });
    }
};