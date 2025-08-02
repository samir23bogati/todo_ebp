import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import 'add_edit_task_page.dart';

enum TaskFilter { all, active, completed }
enum TaskSort { none, byDueDate }


class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.none;


  List<Task> _filterTasks(List<Task> tasks) {
  List<Task> filtered;
  switch (_filter) {
    case TaskFilter.active:
      filtered = tasks.where((t) => !t.isCompleted).toList();
      break;
    case TaskFilter.completed:
      filtered = tasks.where((t) => t.isCompleted).toList();
      break;
    default:
      filtered = tasks;
  }

  if (_sort == TaskSort.byDueDate) {
    filtered.sort((a, b) {
      if (a.dueDate == null && b.dueDate == null) return 0;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });
  }

  return filtered;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TODO Tasks'),
      actions: [
  PopupMenuButton<TaskFilter>(
    onSelected: (filter) {
      setState(() {
        _filter = filter;
      });
    },
    itemBuilder: (_) => [
      const PopupMenuItem(value: TaskFilter.all, child: Text('All')),
      const PopupMenuItem(value: TaskFilter.active, child: Text('Active')),
      const PopupMenuItem(value: TaskFilter.completed, child: Text('Completed')),
    ],
    icon: const Icon(Icons.filter_list),
  ),
  PopupMenuButton<TaskSort>(
    onSelected: (sort) {
      setState(() {
        _sort = sort;
      });
    },
    itemBuilder: (_) => [
      const PopupMenuItem(value: TaskSort.none, child: Text('No Sort')),
      const PopupMenuItem(value: TaskSort.byDueDate, child: Text('Sort by Due Date')),
    ],
    icon: const Icon(Icons.sort),
  ),
],

      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TaskLoaded) {
            final filteredTasks = _filterTasks(state.tasks);
            if (filteredTasks.isEmpty) {
              return const Center(child: Text('No tasks found.'));
            }
            return ListView.builder(
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                return ListTile(
                  leading: Checkbox(
                    value: task.isCompleted,
                    onChanged: (val) {
                      final updatedTask = task.copyWith(isCompleted: val ?? false);
                      context.read<TaskBloc>().add(UpdateTaskEvent(updatedTask));
                    },
                  ),
                  title: Text(
                    task.title,
                    style: TextStyle(
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: task.dueDate != null
                      ? Text('Due: ${task.dueDate!.toLocal().toString().split(' ')[0]}')
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      context.read<TaskBloc>().add(DeleteTaskEvent(task.id));
                    },
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddEditTaskPage(task: task),
                      ),
                    );
                    context.read<TaskBloc>().add(LoadTasks());
                  },
                );
              },
            );
          } else if (state is TaskError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTaskPage()),
          );
          context.read<TaskBloc>().add(LoadTasks());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
