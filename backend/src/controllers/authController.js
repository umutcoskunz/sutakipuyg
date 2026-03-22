const bcrypt = require('bcryptjs');
const asyncHandler = require('../utils/asyncHandler');
const HttpError = require('../utils/httpError');
const userModel = require('../models/userModel');
const reminderModel = require('../models/reminderModel');
const { signToken } = require('../utils/jwt');
const { calculateWaterRecommendation } = require('../services/waterRecommendationService');
const { toCamelReminder } = require('../utils/helpers');

function buildAuthResponse(user) {
  return {
    token: signToken({ userId: user.id }),
    user,
  };
}

exports.register = asyncHandler(async (req, res) => {
  const existing = await userModel.findUserByEmail(req.body.email);
  if (existing) {
    throw new HttpError(409, 'Bu e-posta adresi zaten kayıtlı.');
  }

  const passwordHash = await bcrypt.hash(req.body.password, 10);

  let calculatedGoal = req.body.dailyGoalMl;
  if (!calculatedGoal && req.body.weight && req.body.heightCm && req.body.age && req.body.activityLevel) {
    calculatedGoal = calculateWaterRecommendation({
      weight: Number(req.body.weight),
      height: Number(req.body.heightCm),
      age: Number(req.body.age),
      activityLevel: req.body.activityLevel,
    }).recommendedWaterMl;
  }

  const user = await userModel.createUser({
    firstName: req.body.firstName,
    lastName: req.body.lastName,
    email: req.body.email,
    passwordHash,
    age: req.body.age ?? null,
    weight: req.body.weight ?? null,
    heightCm: req.body.heightCm ?? null,
    gender: req.body.gender ?? null,
    activityLevel: req.body.activityLevel ?? 'low',
    dailyGoalMl: calculatedGoal ?? 2500,
    wakeUpTime: req.body.wakeUpTime ?? '08:00',
    sleepTime: req.body.sleepTime ?? '23:00',
  });

  const reminder = await reminderModel.upsertReminderSettings(user.id, {
    notificationsEnabled: true,
    reminderIntervalMinutes: 120,
    startTime: user.wake_up_time || '08:00',
    endTime: user.sleep_time || '23:00',
    customTimesJson: JSON.stringify([]),
  });

  res.status(201).json({
    ...buildAuthResponse(user),
    reminder: toCamelReminder(reminder),
  });
});

exports.login = asyncHandler(async (req, res) => {
  const userWithPassword = await userModel.findUserByEmail(req.body.email);

  if (!userWithPassword) {
    throw new HttpError(401, 'E-posta veya şifre hatalı.');
  }

  const isMatch = await bcrypt.compare(req.body.password, userWithPassword.password_hash);
  if (!isMatch) {
    throw new HttpError(401, 'E-posta veya şifre hatalı.');
  }

  const user = await userModel.findUserById(userWithPassword.id);
  res.json(buildAuthResponse(user));
});

exports.me = asyncHandler(async (req, res) => {
  const reminder = await reminderModel.getReminderByUserId(req.user.id);
  res.json({
    user: req.user,
    reminder: toCamelReminder(reminder),
  });
});
