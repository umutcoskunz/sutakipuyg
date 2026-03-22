const express = require('express');
const reminderController = require('../controllers/reminderController');
const authMiddleware = require('../middlewares/authMiddleware');
const validateMiddleware = require('../middlewares/validateMiddleware');
const { reminderValidator } = require('../validators/reminderValidators');

const router = express.Router();

router.use(authMiddleware);
router.get('/', reminderController.getReminders);
router.put('/', reminderValidator, validateMiddleware, reminderController.updateReminders);

module.exports = router;
