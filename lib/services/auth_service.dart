import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.read(dioProvider)));

class AuthService {
  final Dio _dio;
  static const _storage = FlutterSecureStorage();
  AuthService(this._dio);

  Future<UserModel> register({required String name, required String email, required String password}) async {
    try {
      final r = await _dio.post(AppConstants.authRegister,
          data: {'name': name, 'email': email, 'password': password});
      final d = r.data as Map<String, dynamic>;
      await _saveTokens(d);
      return UserModel.fromJson(d['user'] as Map<String, dynamic>);
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<UserModel> login({required String email, required String password}) async {
    try {
      final r = await _dio.post(AppConstants.authLogin,
          data: {'email': email, 'password': password});
      final d = r.data as Map<String, dynamic>;
      await _saveTokens(d);
      return UserModel.fromJson(d['user'] as Map<String, dynamic>);
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<UserModel> getProfile() async {
    try {
      final r = await _dio.get(AppConstants.authProfile);
      return UserModel.fromJson(r.data as Map<String, dynamic>);
    } on DioException catch (e) { throw dioErrorToFailure(e); }
  }

  Future<void> logout() async {
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.userIdKey);
  }

  Future<bool> isLoggedIn() async {
    final t = await _storage.read(key: AppConstants.tokenKey);
    return t != null && t.isNotEmpty;
  }

  Future<void> _saveTokens(Map<String, dynamic> d) async {
    final token = d['access_token']?.toString();
    final refresh = d['refresh_token']?.toString();
    final userId = (d['user'] as Map?)?['id']?.toString();
    if (token != null) await _storage.write(key: AppConstants.tokenKey, value: token);
    if (refresh != null) await _storage.write(key: AppConstants.refreshTokenKey, value: refresh);
    if (userId != null) await _storage.write(key: AppConstants.userIdKey, value: userId);
  }
}
