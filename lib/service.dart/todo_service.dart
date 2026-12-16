import 'package:dio/dio.dart';
import 'package:getfly_todo/entities/task.dart';
import 'package:getfly_todo/lib/api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TodoService {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'http://10.0.2.2:5000/api',
      receiveTimeout: Duration(seconds: 10),
      sendTimeout: Duration(seconds: 10),
    ),
  );
  TodoService() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final pref = await SharedPreferences.getInstance();
          final tokens = pref.getString('token');
          if (tokens != null) {
            options.headers['Authorization'] = 'Bearer $tokens';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {},
        onError: (error, handler) {},
      ),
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
        saveToken(token);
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
        saveToken(token);
        print(token);
      }
    } on DioException catch (e) {
      throw e.response?.data['message'] ??
          'Cannot register, try again after sometimes';
    }
  }

  Future<List<Task>> getTasks() async {
    try {
      final response = await dio.get('/tasks');
      return response.data;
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
      final response = await dio.put(
        '/tasks/${task.id}',
        data: {'tasks': task.toJson()},
      );
      return Task.fromJson(response.data);
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Cannot Update task, try again';
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await dio.delete('/tasks/id');
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? 'Cannot Delete task, try again';
    }
  }
}
