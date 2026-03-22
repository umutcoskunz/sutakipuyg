const { pool } = require('../config/db');

async function createWaterLog(userId, amountMl, loggedAt) {
  const [result] = await pool.execute(
    `INSERT INTO water_logs (user_id, amount_ml, logged_at)
     VALUES (?, ?, ?)`,
    [userId, amountMl, loggedAt],
  );

  const [rows] = await pool.execute('SELECT * FROM water_logs WHERE id = ?', [result.insertId]);
  return rows[0];
}

async function getDailyTotal(userId, date) {
  const [rows] = await pool.execute(
    `SELECT COALESCE(SUM(amount_ml), 0) AS totalAmountMl, COUNT(*) AS logCount
     FROM water_logs
     WHERE user_id = ?
       AND DATE(logged_at) = ?`,
    [userId, date],
  );

  return rows[0];
}

async function getHistoryByDate(userId, date) {
  const [rows] = await pool.execute(
    `SELECT id, amount_ml AS amountMl, logged_at AS loggedAt, created_at AS createdAt
     FROM water_logs
     WHERE user_id = ?
       AND DATE(logged_at) = ?
     ORDER BY logged_at DESC`,
    [userId, date],
  );

  return rows;
}

async function getHistory(userId, limit = 30) {
  const safeLimit = Math.max(1, Math.min(Number(limit) || 30, 90));
  const [rows] = await pool.execute(
    `SELECT DATE(logged_at) AS date,
            SUM(amount_ml) AS totalAmountMl,
            COUNT(*) AS logCount
     FROM water_logs
     WHERE user_id = ?
     GROUP BY DATE(logged_at)
     ORDER BY DATE(logged_at) DESC
     LIMIT ${safeLimit}`,
    [userId],
  );

  return rows;
}

async function getDailyTotalsForRange(userId, days) {
  const [rows] = await pool.execute(
    `SELECT DATE(w.logged_at) AS date,
            SUM(w.amount_ml) AS totalAmountMl,
            MAX(u.daily_goal_ml) AS dailyGoalMl
     FROM water_logs w
     INNER JOIN users u ON u.id = w.user_id
     WHERE w.user_id = ?
       AND DATE(w.logged_at) >= DATE_SUB(CURDATE(), INTERVAL ? DAY)
     GROUP BY DATE(w.logged_at)
     ORDER BY DATE(w.logged_at) ASC`,
    [userId, Number(days) - 1],
  );

  return rows.map((row) => ({
    date: row.date,
    totalAmountMl: Number(row.totalAmountMl || 0),
    dailyGoalMl: Number(row.dailyGoalMl || 0),
    goalReached: Number(row.totalAmountMl || 0) >= Number(row.dailyGoalMl || 0),
  }));
}

module.exports = {
  createWaterLog,
  getDailyTotal,
  getHistory,
  getHistoryByDate,
  getDailyTotalsForRange,
};
