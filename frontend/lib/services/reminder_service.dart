import '../models/reminder_model.dart';
import 'api_service.dart';

class ReminderService {
  ReminderService(this._apiService);

  final ApiService _apiService;

  Future<ReminderModel> getReminder() async {
    final response = await _apiService.get('/reminders');
    return ReminderModel.fromJson(
      response.data['reminder'] as Map<String, dynamic>,
    );
  }

  Future<ReminderModel> updateReminder(ReminderModel reminder) async {
    final response = await _apiService.put(
      '/reminders',
      data: reminder.toJson(),
    );
    return ReminderModel.fromJson(
      response.data['reminder'] as Map<String, dynamic>,
    );
  }
}
