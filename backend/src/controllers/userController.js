const asyncHandler = require('../utils/asyncHandler');
const userModel = require('../models/userModel');
const { calculateWaterRecommendation } = require('../services/waterRecommendationService');

exports.getProfile = asyncHandler(async (req, res) => {
  res.json({ user: req.user });
});

exports.updateProfile = asyncHandler(async (req, res) => {
  const user = await userModel.updateUserProfile(req.user.id, {
    firstName: req.body.firstName,
    lastName: req.body.lastName,
    age: req.body.age ?? null,
    weight: req.body.weight ?? null,
    heightCm: req.body.heightCm ?? null,
    gender: req.body.gender ?? null,
    activityLevel: req.body.activityLevel ?? 'low',
    wakeUpTime: req.body.wakeUpTime ?? '08:00',
    sleepTime: req.body.sleepTime ?? '23:00',
  });

  res.json({ user });
});

exports.updateGoal = asyncHandler(async (req, res) => {
  const user = await userModel.updateDailyGoal(req.user.id, Number(req.body.dailyGoalMl));
  res.json({ user });
});

exports.calculateWater = asyncHandler(async (req, res) => {
  const recommendation = calculateWaterRecommendation({
    weight: Number(req.body.weight),
    height: Number(req.body.height),
    age: Number(req.body.age),
    activityLevel: req.body.activityLevel,
  });

  res.json({
    bmi: recommendation.bmi,
    category: recommendation.category,
    recommendedWaterMl: recommendation.recommendedWaterMl,
    recommendedWaterLiters: recommendation.recommendedWaterLiters,
  });
});
