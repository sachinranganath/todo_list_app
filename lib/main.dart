import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'models/task_model.dart';
import 'data/repositories/task_repository.dart';
import 'logic/cubits/task_cubit.dart';
import 'presentation/screens/home_screen.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(TaskPriorityAdapter());
  Hive.registerAdapter(SubTaskAdapter());
  Hive.registerAdapter(TaskAdapter());

  final box = await Hive.openBox<Task>('tasks');

  runApp(MyApp(taskBox: box));
}

class MyApp extends StatelessWidget {
  final Box<Task> taskBox;

  const MyApp({super.key, required this.taskBox});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => TaskRepository(taskBox),
      child: BlocProvider(
        create: (context) =>
            TaskCubit(context.read<TaskRepository>())..loadTasks(),
        child: MaterialApp(
          title: 'Task Manager',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
