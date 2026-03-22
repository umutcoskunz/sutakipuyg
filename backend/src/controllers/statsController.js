const asyncHandler = require('../utils/asyncHandler');
const statsService = require('../services/statsService');
const { formatDateOnly } = require('../utils/helpers');

exports.getDaily = asyncHandler(async (req, res) => {
  const date = req.query.date || formatDateOnly();
  const stats = await statsService.getDailyStats(req.user.id, date);
  res.json(stats);
});

exports.getWeekly = asyncHandler(async (req, res) => {
  const stats = await statsService.getWeeklyStats(req.user.id);
  res.json(stats);
});

exports.getMonthly = asyncHandler(async (req, res) => {
  const stats = await statsService.getMonthlyStats(req.user.id);
  res.json(stats);
});
