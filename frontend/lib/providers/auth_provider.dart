import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/reminder_model.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._apiService) : _authService = AuthService(_apiService);

  final ApiService _apiService;
  late final AuthService _authService;

  UserModel? _user;
  ReminderModel? _reminder;
  bool _loading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  ReminderModel? get reminder => _reminder;
  bool get isLoading => _loading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  Future<void> initialize() async {
    final token = await _apiService.getSavedToken();
    if (token == null) {
      return;
    }

    _loading = true;
    notifyListeners();
    try {
      final payload = await _authService.me();
      _user = payload.user;
      _reminder = payload.reminder;
      _errorMessage = null;
    } on DioException {
      await _apiService.clearToken();
    } catch (_) {
      await _apiService.clearToken();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final payload = await _authService.login(
        email: email,
        password: password,
      );
      await _apiService.persistToken(payload.token);
      _user = payload.user;
      _errorMessage = null;
      return true;
    } on DioException catch (error) {
      _errorMessage = _dioMessage(error);
      return false;
    } catch (_) {
      _errorMessage = 'Giriş sırasında beklenmeyen bir hata oluştu.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(Map<String, dynamic> payload) async {
    _setLoading(true);
    try {
      await _authService.register(payload);
      await _apiService.clearToken();
      _user = null;
      _reminder = null;
      _errorMessage = null;
      return true;
    } on DioException catch (error) {
      _errorMessage = _dioMessage(error);
      return false;
    } catch (_) {
      _errorMessage = 'Kayıt sırasında beklenmeyen bir hata oluştu.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<WaterRecommendationModel?> calculateWater({
    required double weight,
    required double height,
    required int age,
    required String activityLevel,
  }) async {
    try {
      return await _authService.calculateWater(
        weight: weight,
        height: height,
        age: age,
        activityLevel: activityLevel,
      );
    } on DioException catch (error) {
      _errorMessage = _dioMessage(error);
      notifyListeners();
      return null;
    }
  }

  Future<void> logout() async {
    await _apiService.clearToken();
    _user = null;
    _reminder = null;
    notifyListeners();
  }

  void updateReminder(ReminderModel reminder) {
    _reminder = reminder;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String _dioMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'] as String;
    }
    return 'Bir hata oluştu.';
  }
}
