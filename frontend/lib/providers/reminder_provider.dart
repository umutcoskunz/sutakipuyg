import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/reminder_model.dart';
import '../services/notification_service.dart';
import '../services/reminder_service.dart';

class ReminderProvider extends ChangeNotifier {
  ReminderProvider(this._reminderService);

  final ReminderService _reminderService;
  ReminderModel? _reminder;
  bool _loading = false;
  String? _error;

  ReminderModel? get reminder => _reminder;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadReminder() async {
    _loading = true;
    notifyListeners();
    try {
      _reminder = await _reminderService.getReminder();
      _error = null;
    } on DioException catch (error) {
      _error = _message(error);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> saveReminder(ReminderModel reminder) async {
    _loading = true;
    notifyListeners();
    try {
      _reminder = await _reminderService.updateReminder(reminder);
      await NotificationService.instance.syncReminder(_reminder!);
      _error = null;
      return true;
    } on DioException catch (error) {
      _error = _message(error);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  String _message(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'] as String;
    }
    return 'Hatırlatma ayarları kaydedilemedi.';
  }
}
