import '../models/water_log_model.dart';
import 'api_service.dart';

class WaterService {
  WaterService(this._apiService);

  final ApiService _apiService;

  Future<DailyWaterSummary> getToday() async {
    final response = await _apiService.get('/water/today');
    return DailyWaterSummary.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> addWater(int amountMl) async {
    await _apiService.post('/water', data: {'amountMl': amountMl});
  }

  Future<List<HistoryDayModel>> getHistory() async {
    final response = await _apiService.get('/water/history');
    final history = response.data['history'] as List<dynamic>? ?? [];
    return history
        .map((item) => HistoryDayModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<DailyWaterSummary> getHistoryByDate(DateTime date) async {
    final formatted = date.toIso8601String().split('T').first;
    final response = await _apiService.get('/water/history/$formatted');
    return DailyWaterSummary.fromJson(response.data as Map<String, dynamic>);
  }
}
