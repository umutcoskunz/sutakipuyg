const { body } = require('express-validator');

const reminderValidator = [
  body('notificationsEnabled').isBoolean(),
  body('reminderIntervalMinutes').optional({ nullable: true }).isInt({ min: 30, max: 360 }),
  body('startTime').matches(/^([01]\d|2[0-3]):([0-5]\d)$/),
  body('endTime').matches(/^([01]\d|2[0-3]):([0-5]\d)$/),
  body('customTimes').optional().isArray(),
];

module.exports = { reminderValidator };
