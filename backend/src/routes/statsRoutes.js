const express = require('express');
const statsController = require('../controllers/statsController');
const authMiddleware = require('../middlewares/authMiddleware');

const router = express.Router();

router.use(authMiddleware);
router.get('/daily', statsController.getDaily);
router.get('/weekly', statsController.getWeekly);
router.get('/monthly', statsController.getMonthly);

module.exports = router;
