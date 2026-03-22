const asyncHandler = require('../utils/asyncHandler');
const waterLogModel = require('../models/waterLogModel');
const { formatDateOnly, formatDateTimeForMysql } = require('../utils/helpers');

exports.addWater = asyncHandler(async (req, res) => {
  const loggedAt = formatDateTimeForMysql(req.body.loggedAt || new Date());
  const log = await waterLogModel.createWaterLog(
    req.user.id,
    Number(req.body.amountMl),
    loggedAt,
  );
  const today = formatDateOnly(loggedAt);
  const summary = await waterLogModel.getDailyTotal(req.user.id, today);

  res.status(201).json({
    log,
    summary: {
      date: today,
      totalAmountMl: Number(summary.totalAmountMl || 0),
      logCount: Number(summary.logCount || 0),
      dailyGoalMl: Number(req.user.daily_goal_ml || 0),
      percentage: req.user.daily_goal_ml
        ? Math.round((Number(summary.totalAmountMl || 0) / Number(req.user.daily_goal_ml)) * 100)
        : 0,
    },
  });
});

exports.getToday = asyncHandler(async (req, res) => {
  const date = formatDateOnly();
  const summary = await waterLogModel.getDailyTotal(req.user.id, date);
  const logs = await waterLogModel.getHistoryByDate(req.user.id, date);

  res.json({
    date,
    totalAmountMl: Number(summary.totalAmountMl || 0),
    logCount: Number(summary.logCount || 0),
    dailyGoalMl: Number(req.user.daily_goal_ml || 0),
    percentage: req.user.daily_goal_ml
      ? Math.round((Number(summary.totalAmountMl || 0) / Number(req.user.daily_goal_ml)) * 100)
      : 0,
    logs,
  });
});

exports.getHistory = asyncHandler(async (req, res) => {
  const history = await waterLogModel.getHistory(req.user.id, req.query.limit || 30);
  res.json({ history });
});

exports.getHistoryByDate = asyncHandler(async (req, res) => {
  const logs = await waterLogModel.getHistoryByDate(req.user.id, req.params.date);
  const summary = await waterLogModel.getDailyTotal(req.user.id, req.params.date);

  res.json({
    date: req.params.date,
    totalAmountMl: Number(summary.totalAmountMl || 0),
    logCount: Number(summary.logCount || 0),
    logs,
  });
});
