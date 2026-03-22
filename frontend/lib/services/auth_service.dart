import '../models/reminder_model.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthPayload {
  const AuthPayload({required this.user, required this.token, this.reminder});

  final UserModel user;
  final String token;
  final ReminderModel? reminder;
}

class AuthService {
  AuthService(this._apiService);

  final ApiService _apiService;

  Future<AuthPayload> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );

    final data = response.data as Map<String, dynamic>;
    return AuthPayload(
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
    );
  }

  Future<AuthPayload> register(Map<String, dynamic> payload) async {
    final response = await _apiService.post('/auth/register', data: payload);
    final data = response.data as Map<String, dynamic>;

    return AuthPayload(
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: data['token'] as String,
      reminder: data['reminder'] == null
          ? null
          : ReminderModel.fromJson(data['reminder'] as Map<String, dynamic>),
    );
  }

  Future<AuthPayload> me() async {
    final response = await _apiService.get('/auth/me');
    final data = response.data as Map<String, dynamic>;

    return AuthPayload(
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
      token: '',
      reminder: data['reminder'] == null
          ? null
          : ReminderModel.fromJson(data['reminder'] as Map<String, dynamic>),
    );
  }

  Future<WaterRecommendationModel> calculateWater({
    required double weight,
    required double height,
    required int age,
    required String activityLevel,
  }) async {
    final response = await _apiService.post(
      '/users/calculate-water',
      data: {
        'weight': weight,
        'height': height,
        'age': age,
        'activityLevel': activityLevel,
      },
    );

    return WaterRecommendationModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
