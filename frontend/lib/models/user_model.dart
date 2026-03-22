class UserModel {
  const UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.dailyGoalMl,
    required this.wakeUpTime,
    required this.sleepTime,
    this.age,
    this.weight,
    this.heightCm,
    this.gender,
    this.activityLevel = 'low',
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final int dailyGoalMl;
  final String wakeUpTime;
  final String sleepTime;
  final int? age;
  final double? weight;
  final double? heightCm;
  final String? gender;
  final String activityLevel;

  String get fullName => '$firstName $lastName';

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    T? pick<T>(String camel, String snake) =>
        (json[camel] ?? json[snake]) as T?;

    return UserModel(
      id: _toInt(json['id']) ?? 0,
      firstName: pick<String>('firstName', 'first_name') ?? '',
      lastName: pick<String>('lastName', 'last_name') ?? '',
      email: json['email'] as String? ?? '',
      age: _toInt(json['age']),
      weight: _toDouble(json['weight']),
      heightCm: _toDouble(json['heightCm'] ?? json['height_cm']),
      gender: pick<String>('gender', 'gender'),
      activityLevel: pick<String>('activityLevel', 'activity_level') ?? 'low',
      dailyGoalMl: _toInt(json['dailyGoalMl'] ?? json['daily_goal_ml']) ?? 2500,
      wakeUpTime: (pick<String>('wakeUpTime', 'wake_up_time') ?? '08:00')
          .split(':')
          .take(2)
          .join(':'),
      sleepTime: (pick<String>('sleepTime', 'sleep_time') ?? '23:00')
          .split(':')
          .take(2)
          .join(':'),
    );
  }
}
