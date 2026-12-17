import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getfly_todo/entities/task.dart';
import 'package:getfly_todo/provider/api_provider.dart';
import 'package:getfly_todo/screen/home.dart';
import 'package:intl/intl.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  Future<void> _toggleCompleted(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    try {
      await ref
          .read(taskProvider.notifier)
          .updateTask(
            Task(
              id: task.id,
              title: task.title,
              description: task.description,
              priority: task.priority,
              dueDate: task.dueDate,
              completed: !task.completed,
            ),
          );
      if (!context.mounted) return;
      ref.invalidate(taskDetailProvider(taskId));
    } catch (e) {
      if (!context.mounted) return;
      _showError(context, e.toString());
    }
  }

  Future<void> _editTask(BuildContext context, WidgetRef ref, Task task) async {
    final updated = await showTaskFormSheet(context, task: task);
    if (updated == true && context.mounted) {
      ref.invalidate(taskDetailProvider(taskId));
    }
  }

  Future<void> _deleteTask(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await ref.read(taskProvider.notifier).deleteTask(task.id);
      if (!context.mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
      _showError(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskAsync = ref.watch(taskDetailProvider(taskId));
    final colors = Theme.of(context).colorScheme;
    final currentTask = taskAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (currentTask != null) ...[
            IconButton(
              onPressed: () => _editTask(context, ref, currentTask),
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
            ),
            IconButton(
              onPressed: () => _deleteTask(context, ref, currentTask),
              icon: Icon(Icons.delete_outline, color: colors.error),
              tooltip: 'Delete',
            ),
          ],
        ],
      ),
      body: taskAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 52, color: colors.error),
                const SizedBox(height: 12),
                Text(err.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(taskDetailProvider(taskId)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (task) {
          final priorityColor = _priorityColor(task.priority, colors);
          final statusText = _getStatusText(task);
          final statusColor = _getStatusColor(statusText, colors);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status & Priority Chips
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildChip(statusText, statusColor),
                            _buildChip(
                              '${_priorityLabel(task.priority)} Priority',
                              priorityColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Title
                        Text(
                          task.title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.completed
                                    ? colors.onSurfaceVariant
                                    : colors.onSurface,
                              ),
                        ),
                        const SizedBox(height: 12),

                        // Due Date
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                              color: statusText == 'Overdue'
                                  ? colors.error
                                  : colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Due ${_formatDate(task.dueDate)}',
                              style: TextStyle(
                                color: statusText == 'Overdue'
                                    ? colors.error
                                    : colors.onSurfaceVariant,
                                fontWeight: statusText == 'Overdue'
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 28),

                        // Description
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          task.description.trim().isNotEmpty
                              ? task.description
                              : 'No description added.',
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: task.description.trim().isNotEmpty
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                FilledButton.icon(
                  onPressed: () => _toggleCompleted(context, ref, task),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    task.completed
                        ? Icons.undo_rounded
                        : Icons.check_circle_outline,
                  ),
                  label: Text(
                    task.completed ? 'Mark as Incomplete' : 'Mark as Complete',
                  ),
                ),
                const SizedBox(height: 10),

                // Edit Button
                OutlinedButton.icon(
                  onPressed: () => _editTask(context, ref, task),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Task'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(35),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

String _getStatusText(Task task) {
  if (task.completed) return 'Completed';
  return task.dueDate.isBefore(DateTime.now()) ? 'Overdue' : 'Pending';
}

Color _getStatusColor(String status, ColorScheme colors) {
  if (status == 'Completed') return Colors.green.shade700;
  if (status == 'Overdue') return colors.error;
  return colors.primary;
}

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
}

Color _priorityColor(Priority priority, ColorScheme colors) {
  switch (priority) {
    case Priority.low:
      return Colors.green.shade700;
    case Priority.medium:
      return Colors.orange.shade800;
    case Priority.high:
      return colors.error;
  }
}

String _priorityLabel(Priority priority) {
  switch (priority) {
    case Priority.low:
      return 'Low';
    case Priority.medium:
      return 'Medium';
    case Priority.high:
      return 'High';
  }
}

String _formatDate(DateTime date) {
  return DateFormat('MMM d, y • h:mm a').format(date);
}
