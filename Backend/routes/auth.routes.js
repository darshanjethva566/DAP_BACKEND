const express = require('express');
const router = express.Router();
const { register, login, toggleDutyStatus, getUsersByClient, getClientByCode, updateProfile } = require('../controllers/auth.controller');
const upload = require('../middleware/upload');
const { verifyToken } = require('../utils/jwt');

router.post('/register', upload.single('logo'), register);
router.post('/login', upload.none(), login);
router.patch('/toggle-duty', verifyToken, toggleDutyStatus);
router.get('/users', verifyToken, getUsersByClient);
router.get('/client-by-code/:clientCode', getClientByCode);
router.put('/profile', verifyToken, upload.single('logo'), updateProfile);

module.exports = router;
