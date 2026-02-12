import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/task_model.dart';
import '../../core/theme/app_theme.dart';
import 'dart:math';

class TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final int index;

  const TaskListItem({
    super.key,
    required this.task,
    this.onTap,
    required this.onToggle,
    required this.onDelete,
    this.index = 0,
  });

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppTheme.priorityHigh;
      case TaskPriority.medium:
        return AppTheme.priorityMedium;
      case TaskPriority.low:
        return AppTheme.priorityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Animate(
      key: ValueKey(task.id),
      effects: [
        FadeEffect(
          duration: 400.ms,
          curve: Curves.easeOutQuad,
          delay: (min(index, 10) * 50).ms,
        ),
        SlideEffect(
          begin: const Offset(0, 0.2),
          duration: 400.ms,
          curve: Curves.easeOutQuad,
          delay: (min(index, 10) * 50).ms,
        ),
      ],
      child: Column(
        children: [
          Dismissible(
            key: Key(task.id),
            background: Container(
              color: Colors.red[50],
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onDelete(),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Custom Checkbox
                    InkWell(
                      onTap: onToggle,
                      borderRadius: BorderRadius.circular(6),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 24,
                        height: 24,
                        margin: const EdgeInsets.only(top: 2, right: 16),
                        decoration: BoxDecoration(
                          color: task.isCompleted
                              ? Colors.grey[400]
                              : Colors.transparent,
                          border: Border.all(
                            color: task.isCompleted
                                ? Colors.transparent
                                : Colors.grey[300]!,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: task.isCompleted
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: task.isCompleted
                                      ? const Color(0xFF9CA3AF)
                                      : const Color(0xFF1F2937),
                                ),
                          ),
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              task.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: const Color(0xFF6B7280),
                                  ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              // Priority Pill
                              if (task.isCompleted)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.successColor.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppTheme.successColor,
                                      width: 1,
                                    ),
                                  ),
                                  child: const Text(
                                    'COMPLETED',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.successColor,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getPriorityColor(task.priority),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    task.priority.name.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              if (task.subTasks.isNotEmpty) ...[
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.checklist,
                                  size: 14,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${task.subTasks.where((s) => s.isCompleted).length}/${task.subTasks.length}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                              if (task.dueDate != null &&
                                  !task.isCompleted) ...[
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 12,
                                  color: task.dueDate!.isBefore(DateTime.now())
                                      ? Colors.red
                                      : Colors.grey[400],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat.MMMEd().format(task.dueDate!),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color:
                                        task.dueDate!.isBefore(DateTime.now())
                                        ? Colors.red
                                        : Colors.grey[500],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: Colors.grey[100],
            indent: 64,
            endIndent: 24,
          ),
        ],
      ),
    );
  }
}
