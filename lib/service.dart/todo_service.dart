import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:getfly_todo/entities/task.dart';
import 'package:getfly_todo/entities/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TodoService {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://localhost:5000/api',
      receiveTimeout: Duration(seconds: 10),
      sendTimeout: Duration(seconds: 10),
      connectTimeout: Duration(seconds: 10),
    ),
  );
  TodoService() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          debugPrint('BBB request ${options.uri}');
          final pref = await SharedPreferences.getInstance();
          final tokens = pref.getString('token');
          if (tokens != null) {
            options.headers['Authorization'] = 'Bearer $tokens';
          }
          debugPrint('CCC bhej diya');
          handler.next(options);
        },
        onError: (error, handler) async {
          final pref = await SharedPreferences.getInstance();
          if (error.response?.statusCode == 401 &&
              error.requestOptions.path != '/login') {
            await pref.remove('token');
          }
          handler.next(error);
        },
      ),
    );
    dio.interceptors.add(
      LogInterceptor(requestHeader: false, responseHeader: false),
    );
  }
  Future<void> saveToken(String token) async {
    final tokenRef = await SharedPreferences.getInstance();
    await tokenRef.setString('token', token);
  }

  Future<void> logIn(String email, String password) async {
    try {
      final response = await dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );
      if (response.statusCode == 200) {
        final token = response.data['token'];
        await saveToken(token);
        print(token);
      }
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Cannot login try again';
    }
  }

  Future<void> register(String email, String password, String name) async {
    try {
      final response = await dio.post(
        '/register',
        data: {'email': email, 'password': password, 'name': name},
      );
      if (response.statusCode == 201) {
        final token = response.data['token'];
        await saveToken(token);
        print(token);
      }
    } on DioException catch (e) {
      debugPrint(
        '${e.type} | ${e.message} | ${e.response?.statusCode} | ${e.response?.data}',
      );
      throw e.response?.data['message'] ??
          'Cannot register, try again after sometimes';
    }
  }

  Future<List<Task>> getTasks() async {
    try {
      final response = await dio.get('/tasks');
      return (response.data as List).map((e) => Task.fromJson(e)).toList();
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Cannot fetch tasks, try again';
    }
  }

  Future<Task> addTask(Task task) async {
    try {
      final response = await dio.post('/tasks', data: task.toJson());
      return Task.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Cannot Add task, try again';
    }
  }

  Future<Task> updateTask(Task task) async {
    try {
      final response = await dio.put('/tasks/${task.id}', data: task.toJson());
      return Task.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Cannot Update task, try again';
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await dio.delete('/tasks/$id');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Cannot Delete task, try again';
    }
  }

  Future<Task> getDetailTask(String id) async {
    try {
      final response = await dio.get('/tasks/$id');
      return Task.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? e.response?.data['message']?.toString()
          : null;
      throw message ?? e.message ?? 'Failed to load task';
    } catch (_) {
      throw 'Something went wrong while loading the task';
    }
  }

  Future<UserProfile> getProfile() async {
    try {
      final response = await dio.get('/me');
      return UserProfile.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? e.response?.data['message']?.toString()
          : null;
      throw message ?? e.message ?? 'Failed to load profile';
    } catch (_) {
      throw 'Something went wrong while loading profile';
    }
  }

  Future<UserProfile> updateProfile(String name, String email) async {
    try {
      final response = await dio.put(
        '/me',
        data: {'name': name, 'email': email},
      );
      return UserProfile.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? e.response?.data['message']?.toString()
          : null;
      throw message ?? e.message ?? 'Failed to update profile';
    } catch (_) {
      throw 'Something went wrong while updating profile';
    }
  }

  Future<void> changePassword(String current, String newPassword) async {
    try {
      final response = await dio.put(
        '/me/password',
        data: {'currentPassword': current, 'newPassword': newPassword},
      );
      final data = response.data as Map<String, dynamic>;
      final token = data['token']?.toString();
      if (token != null && token.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
      }
    } on DioException catch (e) {
      final message = e.response?.data is Map<String, dynamic>
          ? e.response?.data['message']?.toString()
          : null;
      throw message ?? e.message ?? 'Failed to change password';
    } catch (_) {
      throw 'Something went wrong while changing password';
    }
  }
}
