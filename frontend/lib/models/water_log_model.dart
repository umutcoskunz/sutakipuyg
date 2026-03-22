class WaterLogModel {
  const WaterLogModel({
    required this.id,
    required this.amountMl,
    required this.loggedAt,
  });

  final int id;
  final int amountMl;
  final DateTime loggedAt;

  static int toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  factory WaterLogModel.fromJson(Map<String, dynamic> json) {
    return WaterLogModel(
      id: toInt(json['id']),
      amountMl: toInt(json['amountMl'] ?? json['amount_ml']),
      loggedAt: DateTime.parse(
        (json['loggedAt'] ?? json['logged_at']) as String,
      ),
    );
  }
}

class DailyWaterSummary {
  const DailyWaterSummary({
    required this.date,
    required this.totalAmountMl,
    required this.logCount,
    required this.dailyGoalMl,
    required this.percentage,
    required this.logs,
  });

  final DateTime date;
  final int totalAmountMl;
  final int logCount;
  final int dailyGoalMl;
  final int percentage;
  final List<WaterLogModel> logs;

  factory DailyWaterSummary.fromJson(Map<String, dynamic> json) {
    final rawLogs = (json['logs'] as List<dynamic>? ?? []);
    return DailyWaterSummary(
      date: DateTime.parse(json['date'] as String),
      totalAmountMl: WaterLogModel.toInt(json['totalAmountMl']),
      logCount: WaterLogModel.toInt(json['logCount']),
      dailyGoalMl: WaterLogModel.toInt(json['dailyGoalMl']),
      percentage: WaterLogModel.toInt(json['percentage']),
      logs: rawLogs
          .map((item) => WaterLogModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HistoryDayModel {
  const HistoryDayModel({
    required this.date,
    required this.totalAmountMl,
    required this.logCount,
  });

  final DateTime date;
  final int totalAmountMl;
  final int logCount;

  factory HistoryDayModel.fromJson(Map<String, dynamic> json) {
    return HistoryDayModel(
      date: DateTime.parse(json['date'] as String),
      totalAmountMl: WaterLogModel.toInt(json['totalAmountMl']),
      logCount: WaterLogModel.toInt(json['logCount']),
    );
  }
}
