const { body } = require('express-validator');

const allowedGenders = ['male', 'female', 'other', 'prefer_not_to_say'];
const allowedActivityLevels = ['low', 'medium', 'high'];

const profileValidator = [
  body('firstName').trim().notEmpty().isLength({ min: 2, max: 50 }),
  body('lastName').trim().notEmpty().isLength({ min: 2, max: 50 }),
  body('age').optional({ nullable: true }).isInt({ min: 14, max: 120 }),
  body('weight').optional({ nullable: true }).isFloat({ min: 20, max: 300 }),
  body('heightCm').optional({ nullable: true }).isFloat({ min: 80, max: 260 }),
  body('gender').optional({ nullable: true }).isIn(allowedGenders),
  body('activityLevel').optional({ nullable: true }).isIn(allowedActivityLevels),
  body('wakeUpTime').optional({ nullable: true }).matches(/^([01]\d|2[0-3]):([0-5]\d)$/),
  body('sleepTime').optional({ nullable: true }).matches(/^([01]\d|2[0-3]):([0-5]\d)$/),
];

const goalValidator = [body('dailyGoalMl').isInt({ min: 1500, max: 5000 })];

const calculateWaterValidator = [
  body('weight').isFloat({ min: 20, max: 300 }),
  body('height').isFloat({ min: 80, max: 260 }),
  body('age').isInt({ min: 14, max: 120 }),
  body('activityLevel').isIn(['low', 'medium', 'high']),
];

module.exports = {
  profileValidator,
  goalValidator,
  calculateWaterValidator,
};
