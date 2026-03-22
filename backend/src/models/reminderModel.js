const { pool } = require('../config/db');

async function getReminderByUserId(userId) {
  const [rows] = await pool.execute('SELECT * FROM reminder_settings WHERE user_id = ?', [userId]);
  return rows[0] || null;
}

async function upsertReminderSettings(userId, payload) {
  await pool.execute(
    `INSERT INTO reminder_settings
      (user_id, notifications_enabled, reminder_interval_minutes, start_time, end_time, custom_times_json)
     VALUES (?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE
       notifications_enabled = VALUES(notifications_enabled),
       reminder_interval_minutes = VALUES(reminder_interval_minutes),
       start_time = VALUES(start_time),
       end_time = VALUES(end_time),
       custom_times_json = VALUES(custom_times_json),
       updated_at = NOW()`,
    [
      userId,
      payload.notificationsEnabled,
      payload.reminderIntervalMinutes,
      payload.startTime,
      payload.endTime,
      payload.customTimesJson,
    ],
  );

  return getReminderByUserId(userId);
}

module.exports = {
  getReminderByUserId,
  upsertReminderSettings,
};
