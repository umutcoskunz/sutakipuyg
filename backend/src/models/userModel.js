const { pool } = require('../config/db');

async function createUser(payload) {
  const [result] = await pool.execute(
    `INSERT INTO users
      (first_name, last_name, email, password_hash, age, weight, height_cm, gender, activity_level,
       daily_goal_ml, wake_up_time, sleep_time)
     VALUES
      (:firstName, :lastName, :email, :passwordHash, :age, :weight, :heightCm, :gender, :activityLevel,
       :dailyGoalMl, :wakeUpTime, :sleepTime)`,
    payload,
  );

  return findUserById(result.insertId);
}

async function findUserByEmail(email) {
  const [rows] = await pool.execute('SELECT * FROM users WHERE email = ?', [email]);
  return rows[0] || null;
}

async function findUserById(id) {
  const [rows] = await pool.execute(
    `SELECT id, first_name, last_name, email, age, weight, height_cm, gender, activity_level,
            daily_goal_ml, wake_up_time, sleep_time, created_at, updated_at
     FROM users
     WHERE id = ?`,
    [id],
  );

  return rows[0] || null;
}

async function updateUserProfile(userId, payload) {
  await pool.execute(
    `UPDATE users
     SET first_name = :firstName,
         last_name = :lastName,
         age = :age,
         weight = :weight,
         height_cm = :heightCm,
         gender = :gender,
         activity_level = :activityLevel,
         wake_up_time = :wakeUpTime,
         sleep_time = :sleepTime,
         updated_at = NOW()
     WHERE id = :userId`,
    { ...payload, userId },
  );

  return findUserById(userId);
}

async function updateDailyGoal(userId, dailyGoalMl) {
  await pool.execute(
    `UPDATE users
     SET daily_goal_ml = ?, updated_at = NOW()
     WHERE id = ?`,
    [dailyGoalMl, userId],
  );

  return findUserById(userId);
}

module.exports = {
  createUser,
  findUserByEmail,
  findUserById,
  updateDailyGoal,
  updateUserProfile,
};
