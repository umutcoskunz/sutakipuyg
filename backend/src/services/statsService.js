const waterLogModel = require('../models/waterLogModel');

async function getDailyStats(userId, date) {
  const summary = await waterLogModel.getDailyTotal(userId, date);
  return {
    date,
    totalAmountMl: summary.totalAmountMl,
    logCount: summary.logCount,
  };
}

async function getWeeklyStats(userId) {
  const days = await waterLogModel.getDailyTotalsForRange(userId, 7);
  const total = days.reduce((sum, item) => sum + item.totalAmountMl, 0);
  const reachedDays = days.filter((item) => item.goalReached).length;

  return {
    days,
    averageAmountMl: days.length ? Math.round(total / days.length) : 0,
    goalReachedDays: reachedDays,
  };
}

async function getMonthlyStats(userId) {
  const days = await waterLogModel.getDailyTotalsForRange(userId, 30);
  const total = days.reduce((sum, item) => sum + item.totalAmountMl, 0);
  const reachedDays = days.filter((item) => item.goalReached).length;

  return {
    days,
    averageAmountMl: days.length ? Math.round(total / days.length) : 0,
    goalReachedDays: reachedDays,
  };
}

module.exports = {
  getDailyStats,
  getWeeklyStats,
  getMonthlyStats,
};
