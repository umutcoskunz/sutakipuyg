const { body, query, param } = require('express-validator');

const waterLogValidator = [
  body('amountMl').isInt({ min: 1, max: 5000 }),
  body('loggedAt').optional().isISO8601(),
];

const historyValidator = [query('limit').optional().isInt({ min: 1, max: 90 })];

const historyByDateValidator = [param('date').matches(/^\d{4}-\d{2}-\d{2}$/)];

module.exports = {
  waterLogValidator,
  historyValidator,
  historyByDateValidator,
};
