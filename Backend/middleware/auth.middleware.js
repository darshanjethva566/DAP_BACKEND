const jwt = require('jsonwebtoken');

const protect = (req, res, next) => {
    const token = req.headers.authorization?.split(" ")[1]; // "Bearer TOKEN"
    if (!token) {
        return res.status(401).json({ message: "No token provided. Unauthorized access." });
    }

    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.user = decoded; // Attaching user data from token to request object
        next();
    } catch (err) {
        // Handling token expiration and general errors
        if (err.name === 'TokenExpiredError') {
            return res.status(403).json({ message: "Token has expired, please log in again." });
        }
        return res.status(403).json({ message: "Token is invalid or malformed." });
    }
};

module.exports = { protect };
