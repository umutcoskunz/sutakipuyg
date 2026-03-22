class ReminderModel {
  const ReminderModel({
    required this.notificationsEnabled,
    required this.startTime,
    required this.endTime,
    this.reminderIntervalMinutes,
    this.customTimes = const [],
  });

  final bool notificationsEnabled;
  final int? reminderIntervalMinutes;
  final String startTime;
  final String endTime;
  final List<String> customTimes;

  factory ReminderModel.fromJson(Map<String, dynamic> json) {
    final rawTimes = json['customTimes'] as List<dynamic>? ?? [];
    return ReminderModel(
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
      reminderIntervalMinutes: (json['reminderIntervalMinutes'] as num?)
          ?.toInt(),
      startTime: json['startTime'] as String? ?? '08:00',
      endTime: json['endTime'] as String? ?? '23:00',
      customTimes: rawTimes.map((item) => item.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'reminderIntervalMinutes': reminderIntervalMinutes,
      'startTime': startTime,
      'endTime': endTime,
      'customTimes': customTimes,
    };
  }
}

class WaterRecommendationModel {
  const WaterRecommendationModel({
    required this.bmi,
    required this.category,
    required this.recommendedWaterMl,
    required this.recommendedWaterLiters,
  });

  final double bmi;
  final String category;
  final int recommendedWaterMl;
  final double recommendedWaterLiters;

  factory WaterRecommendationModel.fromJson(Map<String, dynamic> json) {
    return WaterRecommendationModel(
      bmi: (json['bmi'] as num).toDouble(),
      category: json['category'] as String,
      recommendedWaterMl: (json['recommendedWaterMl'] as num).toInt(),
      recommendedWaterLiters: (json['recommendedWaterLiters'] as num)
          .toDouble(),
    );
  }
}
