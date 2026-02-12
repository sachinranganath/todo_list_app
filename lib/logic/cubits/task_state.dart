part of 'task_cubit.dart';

enum TaskStatus { initial, loading, success, failure }

enum TaskFilter { all, completed, pending }

enum TaskCategory { all, high, medium, low }

class TaskState extends Equatable {
  final List<Task> tasks;
  final TaskStatus status;
  final TaskFilter filter;
  final TaskCategory selectedCategory;
  final String? errorMessage;

  const TaskState({
    this.tasks = const [],
    this.status = TaskStatus.initial,
    this.filter = TaskFilter.all,
    this.selectedCategory = TaskCategory.all,
    this.errorMessage,
  });

  List<Task> get filteredTasks {
    List<Task> result = tasks;

    switch (filter) {
      case TaskFilter.completed:
        result = result.where((task) => task.isCompleted).toList();
        break;
      case TaskFilter.pending:
        result = result.where((task) => !task.isCompleted).toList();
        break;
      default:
        break;
    }

    if (selectedCategory != TaskCategory.all) {
      TaskPriority? targetPriority;
      switch (selectedCategory) {
        case TaskCategory.high:
          targetPriority = TaskPriority.high;
          break;
        case TaskCategory.medium:
          targetPriority = TaskPriority.medium;
          break;
        case TaskCategory.low:
          targetPriority = TaskPriority.low;
          break;
        default:
          break;
      }

      if (targetPriority != null) {
        result = result
            .where((task) => task.priority == targetPriority)
            .toList();
      }
    }

    return result;
  }

  TaskState copyWith({
    List<Task>? tasks,
    TaskStatus? status,
    TaskFilter? filter,
    TaskCategory? selectedCategory,
    String? errorMessage,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      status: status ?? this.status,
      filter: filter ?? this.filter,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    tasks,
    status,
    filter,
    selectedCategory,
    errorMessage,
  ];
}
