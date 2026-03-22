import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/water_log_model.dart';
import '../services/water_service.dart';

class WaterProvider extends ChangeNotifier {
  WaterProvider(this._waterService);

  final WaterService _waterService;

  DailyWaterSummary? _today;
  List<HistoryDayModel> _history = [];
  bool _loading = false;
  String? _error;

  DailyWaterSummary? get today => _today;
  List<HistoryDayModel> get history => _history;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadDashboard() async {
    _loading = true;
    notifyListeners();
    try {
      _today = await _waterService.getToday();
      _history = await _waterService.getHistory();
      _error = null;
    } on DioException catch (error) {
      _error = _message(error);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addWater(int amountMl) async {
    _loading = true;
    notifyListeners();
    try {
      await _waterService.addWater(amountMl);
      _today = await _waterService.getToday();
      _history = await _waterService.getHistory();
      _error = null;
      return true;
    } on DioException catch (error) {
      _error = _message(error);
      return false;
    } catch (_) {
      _error = 'Su eklenirken beklenmeyen bir hata oluştu.';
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
    return 'Su verileri alınamadı.';
  }
}
