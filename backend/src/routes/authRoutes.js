const express = require('express');
const authController = require('../controllers/authController');
const authMiddleware = require('../middlewares/authMiddleware');
const validateMiddleware = require('../middlewares/validateMiddleware');
const { registerValidator, loginValidator } = require('../validators/authValidators');

const router = express.Router();

router.post('/register', registerValidator, validateMiddleware, authController.register);
router.post('/login', loginValidator, validateMiddleware, authController.login);
router.get('/me', authMiddleware, authController.me);

module.exports = router;
