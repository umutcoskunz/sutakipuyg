const express = require('express');
const userController = require('../controllers/userController');
const authMiddleware = require('../middlewares/authMiddleware');
const validateMiddleware = require('../middlewares/validateMiddleware');
const {
  profileValidator,
  goalValidator,
  calculateWaterValidator,
} = require('../validators/userValidators');

const router = express.Router();

router.post('/calculate-water', calculateWaterValidator, validateMiddleware, userController.calculateWater);
router.use(authMiddleware);
router.get('/profile', userController.getProfile);
router.put('/profile', profileValidator, validateMiddleware, userController.updateProfile);
router.put('/goal', goalValidator, validateMiddleware, userController.updateGoal);

module.exports = router;
