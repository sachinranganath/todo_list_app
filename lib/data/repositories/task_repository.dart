import 'package:hive_flutter/hive_flutter.dart';
import '../../models/task_model.dart';

class TaskRepository {
  final Box<Task> _box;

  TaskRepository(this._box);

  Future<void> addTask(Task task) async {
    await _box.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  List<Task> getTasks() {
    return _box.values.toList();
  }
}
