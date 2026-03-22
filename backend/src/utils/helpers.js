function toCamelReminder(row) {
  if (!row) return null;

  let customTimes = [];
  const rawCustomTimes = row.custom_times_json;

  if (Array.isArray(rawCustomTimes)) {
    customTimes = rawCustomTimes;
  } else if (typeof rawCustomTimes === 'string' && rawCustomTimes.trim()) {
    try {
      customTimes = JSON.parse(rawCustomTimes);
    } catch (_error) {
      customTimes = [];
    }
  }

  return {
    notificationsEnabled: Boolean(row.notifications_enabled),
    reminderIntervalMinutes: row.reminder_interval_minutes,
    startTime: row.start_time,
    endTime: row.end_time,
    customTimes,
  };
}

function clamp(value, min, max) {
  return Math.min(Math.max(value, min), max);
}

function formatDateOnly(dateValue = new Date()) {
  return new Date(dateValue).toISOString().split('T')[0];
}

function formatDateTimeForMysql(dateValue = new Date()) {
  const date = new Date(dateValue);
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, '0');
  const day = String(date.getDate()).padStart(2, '0');
  const hours = String(date.getHours()).padStart(2, '0');
  const minutes = String(date.getMinutes()).padStart(2, '0');
  const seconds = String(date.getSeconds()).padStart(2, '0');

  return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`;
}

module.exports = {
  clamp,
  formatDateOnly,
  formatDateTimeForMysql,
  toCamelReminder,
};
