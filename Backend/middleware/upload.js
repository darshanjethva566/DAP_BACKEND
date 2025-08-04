const multer = require('multer');


const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, 'upload/');
    },
    filename: function (req, file, cb) {
        cb(null, Date.now() + '-' + file.originalname)
    }
});

//http://localhost:3000/files/1742640953056-app_logo.jpg
const upload = multer({ storage });

module.exports = upload;
