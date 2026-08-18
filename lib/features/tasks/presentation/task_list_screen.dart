import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geofield/core/theme/app_theme.dart';
import 'package:geofield/features/tasks/presentation/task_controller.dart';
import 'package:geofield/features/tasks/domain/field_task.dart';
import 'package:intl/intl.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas Hari Ini'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(taskListControllerProvider.notifier).refresh(),
          ),
        ],
      ),
      body: tasksAsync.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return const Center(child: Text('Tidak ada tugas untuk hari ini!'));
          }

          // Group tasks by status
          final assigned = tasks.where((t) => t.status == 'Assigned').toList();
          final inProgress = tasks.where((t) => t.status == 'In Progress').toList();
          final completed = tasks.where((t) => t.status == 'Completed').toList();

          return RefreshIndicator(
            onRefresh: () => ref.read(taskListControllerProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                if (inProgress.isNotEmpty) ...[
                  _buildSectionTitle(context, 'Dalam Proses'),
                  ...inProgress.map((t) => _TaskCard(task: t)),
                  const SizedBox(height: 16),
                ],
                if (assigned.isNotEmpty) ...[
                  _buildSectionTitle(context, 'Ditugaskan'),
                  ...assigned.map((t) => _TaskCard(task: t)),
                  const SizedBox(height: 16),
                ],
                if (completed.isNotEmpty) ...[
                  _buildSectionTitle(context, 'Selesai'),
                  ...completed.map((t) => _TaskCard(task: t)),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.textSecondaryColor,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final FieldTask task;

  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    IconData statusIcon;
    Color statusColor;

    switch (task.status) {
      case 'Completed':
        statusIcon = Icons.check_circle;
        statusColor = AppTheme.successColor;
        break;
      case 'In Progress':
        statusIcon = Icons.play_circle_fill;
        statusColor = AppTheme.accentColor;
        break;
      default:
        statusIcon = Icons.radio_button_unchecked;
        statusColor = AppTheme.textSecondaryColor;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navigate to the object detail related to this task
          context.push('/object/${task.objectId}');
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(statusIcon, color: statusColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                    ),
                  ),
                  Text(
                    DateFormat('HH:mm').format(task.scheduledAt),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 28.0), // Align with text
                child: Text(
                  '${task.objectId} • 1 Objek',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
