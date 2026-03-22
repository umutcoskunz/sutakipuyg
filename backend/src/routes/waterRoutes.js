const express = require('express');
const authMiddleware = require('../middlewares/authMiddleware');
const validateMiddleware = require('../middlewares/validateMiddleware');
const waterController = require('../controllers/waterController');
const {
  waterLogValidator,
  historyValidator,
  historyByDateValidator,
} = require('../validators/waterValidators');

const router = express.Router();

router.use(authMiddleware);
router.post('/', waterLogValidator, validateMiddleware, waterController.addWater);
router.get('/today', waterController.getToday);
router.get('/history', historyValidator, validateMiddleware, waterController.getHistory);
router.get('/history/:date', historyByDateValidator, validateMiddleware, waterController.getHistoryByDate);

module.exports = router;
