import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getfly_todo/entities/task.dart';
import 'package:getfly_todo/entities/user_profile.dart';
import 'package:getfly_todo/service.dart/todo_service.dart';

final apiProvider = Provider((ref) => TodoService());

final taskDetailProvider = FutureProvider.autoDispose.family<Task, String>((
  ref,
  id,
) async {
  return ref.read(apiProvider).getDetailTask(id);
});

final profileProvider = FutureProvider.autoDispose<UserProfile>((ref) async {
  return ref.read(apiProvider).getProfile();
});

class TaskNotifier extends AsyncNotifier<List<Task>> {
  @override
  FutureOr<List<Task>> build() async {
    try {
      final tasks = await ref.read(apiProvider).getTasks();
      debugPrint('TASKS OK ${tasks.length}');
      return tasks;
    } catch (e, st) {
      debugPrint('TASKS ERROR $e\n$st');
      rethrow;
    }
  }

  Future<void> addTask(Task task) async {
    await ref.read(apiProvider).addTask(task);
    ref.invalidateSelf();
  }

  Future<void> updateTask(Task task) async {
    await ref.read(apiProvider).updateTask(task);
    ref.invalidateSelf();
  }

  Future<void> deleteTask(String id) async {
    await ref.read(apiProvider).deleteTask(id);
    ref.invalidateSelf();
  }
}

final taskProvider = AsyncNotifierProvider<TaskNotifier, List<Task>>(
  () => TaskNotifier(),
);
