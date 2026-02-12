import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/task_model.dart';
import '../../data/repositories/task_repository.dart';

part 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository _repository;

  TaskCubit(this._repository) : super(const TaskState());

  void loadTasks() {
    final tasks = _repository.getTasks();
    emit(state.copyWith(tasks: tasks, status: TaskStatus.success));
  }

  Future<void> addTask(Task task) async {
    try {
      await _repository.addTask(task);
      loadTasks();
    } catch (e) {
      emit(
        state.copyWith(status: TaskStatus.failure, errorMessage: e.toString()),
      );
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _repository.updateTask(task);
      loadTasks();
    } catch (e) {
      emit(
        state.copyWith(status: TaskStatus.failure, errorMessage: e.toString()),
      );
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      loadTasks();
    } catch (e) {
      emit(
        state.copyWith(status: TaskStatus.failure, errorMessage: e.toString()),
      );
    }
  }

  void setFilter(TaskFilter filter) {
    emit(state.copyWith(filter: filter));
  }

  void setTaskCategory(TaskCategory category) {
    emit(state.copyWith(selectedCategory: category));
  }
}
