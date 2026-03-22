const { clamp } = require('../utils/helpers');

function getBmiCategory(bmi) {
  if (bmi < 18.5) return 'underweight';
  if (bmi < 25) return 'normal';
  if (bmi < 30) return 'overweight';
  return 'obese';
}

function getActivityAdjustment(activityLevel) {
  const map = {
    low: 0,
    medium: 500,
    high: 1000,
  };

  return map[activityLevel] ?? 0;
}

function getBmiAdjustment(category) {
  const map = {
    underweight: 250,
    normal: 0,
    overweight: -250,
    obese: -500,
  };

  return map[category] ?? 0;
}

function getAgeAdjustment(age) {
  if (age >= 55) return -200;
  if (age >= 30) return -100;
  return 0;
}

function calculateWaterRecommendation({ weight, height, age, activityLevel }) {
  const heightMeters = height / 100;
  const bmi = Number((weight / (heightMeters * heightMeters)).toFixed(1));
  const category = getBmiCategory(bmi);

  const recommendedWaterMl = clamp(
    Math.round(
      weight * 35 +
        getActivityAdjustment(activityLevel) +
        getBmiAdjustment(category) +
        getAgeAdjustment(age),
    ),
    1500,
    5000,
  );

  return {
    bmi,
    category,
    recommendedWaterMl,
    recommendedWaterLiters: Number((recommendedWaterMl / 1000).toFixed(1)),
  };
}

module.exports = {
  calculateWaterRecommendation,
  getBmiCategory,
};
