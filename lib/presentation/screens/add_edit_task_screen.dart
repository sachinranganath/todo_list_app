import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../models/task_model.dart';
import '../../logic/cubits/task_cubit.dart';
import '../../core/theme/app_theme.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final TextEditingController _subTaskTitleController = TextEditingController();
  DateTime? _dueDate;
  TaskPriority _priority = TaskPriority.low;
  List<SubTask> _subTasks = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );
    _dueDate = widget.task?.dueDate;
    _priority = widget.task?.priority ?? TaskPriority.low;
    _subTasks = widget.task?.subTasks.map((s) => s.copyWith()).toList() ?? [];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _subTaskTitleController.dispose();
    super.dispose();
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final task = Task(
        id: widget.task?.id ?? const Uuid().v4(),
        title: _titleController.text,
        description: _descriptionController.text,
        dueDate: _dueDate,
        priority: _priority,
        isCompleted: widget.task?.isCompleted ?? false,
        subTasks: _subTasks,
      );

      if (widget.task == null) {
        context.read<TaskCubit>().addTask(task);
      } else {
        context.read<TaskCubit>().updateTask(task);
      }

      Navigator.pop(context);
    }
  }

  void _addSubTask() {
    if (_subTaskTitleController.text.isNotEmpty) {
      setState(() {
        _subTasks.add(
          SubTask(id: const Uuid().v4(), title: _subTaskTitleController.text),
        );
        _subTaskTitleController.clear();
      });
    }
  }

  void _toggleSubTask(int index) {
    setState(() {
      _subTasks[index] = _subTasks[index].copyWith(
        isCompleted: !_subTasks[index].isCompleted,
      );
    });
  }

  void _removeSubTask(int index) {
    setState(() {
      _subTasks.removeAt(index);
    });
  }

  Future<void> _pickDate() async {
    final primaryColor = Theme.of(context).colorScheme.primary;

    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: primaryColor),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.close,
            color: Theme.of(context).colorScheme.onSurface,
            size: 28,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      style: Theme.of(
                        context,
                      ).textTheme.displayLarge?.copyWith(fontSize: 32),
                      decoration: InputDecoration(
                        hintText: 'Enter new task...',
                        hintStyle: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(
                              fontSize: 32,
                              color: const Color(0xFFD1D5DB),
                            ),
                        border: InputBorder.none,
                      ),
                      maxLines: null,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter a title'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    // Subtasks section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subtasks',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: const Color(0xFF6B7280),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        ...List.generate(_subTasks.length, (index) {
                          final subTask = _subTasks[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () => _toggleSubTask(index),
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: subTask.isCompleted
                                            ? Colors.transparent
                                            : const Color(0xFFD1D5DB),
                                        width: 1.5,
                                      ),
                                      color: subTask.isCompleted
                                          ? AppTheme.successColor
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: subTask.isCompleted
                                        ? const Icon(
                                            Icons.check,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    subTask.title,
                                    style: TextStyle(
                                      decoration: subTask.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: subTask.isCompleted
                                          ? const Color(0xFF9CA3AF)
                                          : const Color(0xFF1F2937),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    size: 20,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                  onPressed: () => _removeSubTask(index),
                                ),
                              ],
                            ),
                          );
                        }),
                        Row(
                          children: [
                            const SizedBox(width: 32),
                            Expanded(
                              child: TextFormField(
                                controller: _subTaskTitleController,
                                decoration: const InputDecoration(
                                  hintText: 'Add a subtask...',
                                  hintStyle: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                  border: InputBorder.none,
                                ),
                                style: const TextStyle(fontSize: 14),
                                onFieldSubmitted: (_) => _addSubTask(),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline,
                                color: AppTheme.primaryColor,
                              ),
                              onPressed: _addSubTask,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _descriptionController,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(fontSize: 18),
                      decoration: InputDecoration(
                        hintText: 'Add description...',
                        hintStyle: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(
                              fontSize: 18,
                              color: const Color(0xFF9CA3AF),
                            ),
                        border: InputBorder.none,
                        prefixIcon: const Icon(
                          Icons.notes,
                          color: Color(0xFF9CA3AF),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                    ),
                    const SizedBox(height: 32),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: TaskPriority.values.map((p) {
                        final isSelected = _priority == p;
                        Color color;
                        switch (p) {
                          case TaskPriority.high:
                            color = AppTheme.priorityHigh;
                            break;
                          case TaskPriority.medium:
                            color = AppTheme.priorityMedium;
                            break;
                          case TaskPriority.low:
                            color = AppTheme.priorityLow;
                            break;
                        }
                        return InkWell(
                          onTap: () => setState(() => _priority = p),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? color
                                  : color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              p.name.toUpperCase(),
                              style: TextStyle(
                                color: isSelected ? Colors.white : color,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.calendar_today,
                      color: _dueDate != null
                          ? Theme.of(context).colorScheme.primary
                          : const Color(0xFF6B7280),
                    ),
                    onPressed: _pickDate,
                  ),
                ),
                if (_dueDate != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    DateFormat.MMMEd().format(_dueDate!),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(
                        context,
                      ).floatingActionButtonTheme.backgroundColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      widget.task == null ? 'Create Task' : 'Update Task',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
