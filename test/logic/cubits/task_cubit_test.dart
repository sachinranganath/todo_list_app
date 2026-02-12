import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todo_list_app/logic/cubits/task_cubit.dart';
import 'package:todo_list_app/data/repositories/task_repository.dart';
import 'package:todo_list_app/models/task_model.dart';
import 'package:hive/hive.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

class MockBox extends Mock implements Box<Task> {}

void main() {
  group('TaskCubit', () {
    late TaskRepository repository;
    late Task task;

    setUpAll(() {
      registerFallbackValue(Task(id: 'fallback', title: 'fallback'));
    });

    setUp(() {
      repository = MockTaskRepository();
      task = const Task(id: '1', title: 'Test Task');
    });

    // Loading tests
    blocTest<TaskCubit, TaskState>(
      'emits [TaskStatus.success] with tasks when loadTasks is called',
      build: () {
        when(() => repository.getTasks()).thenReturn([task]);
        return TaskCubit(repository);
      },
      act: (cubit) => cubit.loadTasks(),
      expect: () => [
        TaskState(status: TaskStatus.success, tasks: [task]),
      ],
    );

    // Adding tasks
    blocTest<TaskCubit, TaskState>(
      'emits success state after adding task successfully',
      build: () {
        when(() => repository.addTask(any())).thenAnswer((_) async {});
        when(() => repository.getTasks()).thenReturn([task]);
        return TaskCubit(repository);
      },
      act: (cubit) => cubit.addTask(task),
      expect: () => [
        TaskState(status: TaskStatus.success, tasks: [task]),
      ],
      verify: (_) {
        verify(() => repository.addTask(task)).called(1);
      },
    );

    // Filter tests
    blocTest<TaskCubit, TaskState>(
      'emits filtered state correctly',
      build: () => TaskCubit(repository),
      act: (cubit) => cubit.setFilter(TaskFilter.completed),
      expect: () => [const TaskState(filter: TaskFilter.completed)],
    );
  });
}
