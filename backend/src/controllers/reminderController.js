const asyncHandler = require('../utils/asyncHandler');
const reminderModel = require('../models/reminderModel');
const { toCamelReminder } = require('../utils/helpers');

exports.getReminders = asyncHandler(async (req, res) => {
  const reminder = await reminderModel.getReminderByUserId(req.user.id);
  res.json({
    reminder: toCamelReminder(reminder),
  });
});

exports.updateReminders = asyncHandler(async (req, res) => {
  const reminder = await reminderModel.upsertReminderSettings(req.user.id, {
    notificationsEnabled: req.body.notificationsEnabled,
    reminderIntervalMinutes: req.body.reminderIntervalMinutes ?? null,
    startTime: req.body.startTime,
    endTime: req.body.endTime,
    customTimesJson: JSON.stringify(req.body.customTimes ?? []),
  });

  res.json({
    reminder: toCamelReminder(reminder),
  });
});
