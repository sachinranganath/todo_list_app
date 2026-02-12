import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../logic/cubits/task_cubit.dart';
import '../../core/theme/app_theme.dart';
import '../../models/task_model.dart';

import '../widgets/task_list_item.dart';
import 'add_edit_task_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TaskCubit, TaskState>(
        listener: (context, state) {
          if (state.status == TaskStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.errorMessage}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final filteredTasks = state.filteredTasks.toList()
            ..sort((a, b) => b.priority.index.compareTo(a.priority.index));

          final pendingTasks = filteredTasks
              .where((t) => !t.isCompleted)
              .toList();
          final completedTasks = filteredTasks
              .where((t) => t.isCompleted)
              .toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                floating: true,
                pinned: true,
                elevation: 0,
                expandedHeight: 120.0,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
                  centerTitle: false,
                  title: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Today',
                          style: Theme.of(
                            context,
                          ).textTheme.displayMedium?.copyWith(fontSize: 28),
                        ),
                        const TextSpan(text: '  '),
                        TextSpan(
                          text: DateFormat.MMMd().format(DateTime.now()),
                          style: Theme.of(context).textTheme.displayMedium
                              ?.copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF9CA3AF),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: const [SizedBox(width: 16)],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.4,
                    children: [
                      _buildPrioritySummaryCard(
                        context,
                        'ALL',
                        state.tasks.length,
                        AppTheme.primaryColor,
                        isSelected: state.selectedCategory == TaskCategory.all,
                        onTap: () => context.read<TaskCubit>().setTaskCategory(
                          TaskCategory.all,
                        ),
                      ),
                      _buildPrioritySummaryCard(
                        context,
                        'HIGH',
                        state.tasks
                            .where((t) => t.priority == TaskPriority.high)
                            .length,
                        AppTheme.priorityHigh,
                        isSelected: state.selectedCategory == TaskCategory.high,
                        onTap: () => context.read<TaskCubit>().setTaskCategory(
                          TaskCategory.high,
                        ),
                      ),
                      _buildPrioritySummaryCard(
                        context,
                        'MEDIUM',
                        state.tasks
                            .where((t) => t.priority == TaskPriority.medium)
                            .length,
                        AppTheme.priorityMedium,
                        isSelected:
                            state.selectedCategory == TaskCategory.medium,
                        onTap: () => context.read<TaskCubit>().setTaskCategory(
                          TaskCategory.medium,
                        ),
                      ),
                      _buildPrioritySummaryCard(
                        context,
                        'LOW',
                        state.tasks
                            .where((t) => t.priority == TaskPriority.low)
                            .length,
                        AppTheme.priorityLow,
                        isSelected: state.selectedCategory == TaskCategory.low,
                        onTap: () => context.read<TaskCubit>().setTaskCategory(
                          TaskCategory.low,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Text(
                    'Active Tasks',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),

              if (pendingTasks.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                    child: Text(
                      'Pending',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF6B7280),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final task = pendingTasks[index];
                    return _buildTaskItem(context, task);
                  }, childCount: pendingTasks.length),
                ),
              ],

              if (completedTasks.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Text(
                      'Completed',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: const Color(0xFF6B7280),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final task = completedTasks[index];
                    return _buildTaskItem(context, task);
                  }, childCount: completedTasks.length),
                ),
              ],

              if (pendingTasks.isEmpty && completedTasks.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tasks for today',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
          );
        },
        backgroundColor: const Color(0xFF3A3A3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildPrioritySummaryCard(
    BuildContext context,
    String label,
    int count,
    Color color, {
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.2),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    blurStyle: BlurStyle.outer,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(BuildContext context, Task task) {
    return TaskListItem(
      task: task,
      onTap: task.isCompleted
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditTaskScreen(task: task),
                ),
              );
            },
      onToggle: () {
        final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
        context.read<TaskCubit>().updateTask(updatedTask);
      },
      onDelete: () {
        context.read<TaskCubit>().deleteTask(task.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task "${task.title}" deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                context.read<TaskCubit>().addTask(task);
              },
            ),
          ),
        );
      },
    );
  }
}
