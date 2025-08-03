import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import 'add_edit_task_page.dart';
import 'package:ebp_todoapp/presentation/widgets/exports.dart';


enum TaskFilter { all, active, completed }
enum TaskSort { none, byDueDate }
enum TaskPriorityFilter {all,high,medium,low}

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.none;
  TaskPriorityFilter _priorityFilter = TaskPriorityFilter.all;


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

 switch (_priorityFilter) {
      case TaskPriorityFilter.high:
        filtered = filtered.where((t) => t.priority.toLowerCase() == 'high').toList();
        break;
      case TaskPriorityFilter.medium:
        filtered = filtered.where((t) => t.priority.toLowerCase() == 'medium').toList();
        break;
      case TaskPriorityFilter.low:
        filtered = filtered.where((t) => t.priority.toLowerCase() == 'low').toList();
        break;
      default:
        break;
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
  final screenWidth = MediaQuery.of(context).size.width;
  final screenHeight = MediaQuery.of(context).size.height;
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
            itemBuilder: (_) => const [
              PopupMenuItem(value: TaskFilter.all, child: Text('All')),
              PopupMenuItem(value: TaskFilter.active, child: Text('Active')),
              PopupMenuItem(
                  value: TaskFilter.completed, child: Text('Completed')),
            ],
            icon: const Icon(Icons.filter_list),
          ),
          PopupMenuButton<TaskSort>(
            onSelected: (sort) {
              setState(() {
                _sort = sort;
              });
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: TaskSort.none, child: Text('No Sort')),
              PopupMenuItem(
                  value: TaskSort.byDueDate, child: Text('Sort by Due Date')),
            ],
            icon: const Icon(Icons.sort),
          ),
          PopupMenuButton<TaskPriorityFilter>(
            onSelected: (priority) {
              setState(() {
                _priorityFilter = priority;
              });
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                  value: TaskPriorityFilter.all,
                  child: Text('All Priorities')),
              PopupMenuItem(
                  value: TaskPriorityFilter.high, child: Text('High Priority')),
              PopupMenuItem(
                  value: TaskPriorityFilter.medium,
                  child: Text('Medium Priority')),
              PopupMenuItem(
                  value: TaskPriorityFilter.low, child: Text('Low Priority')),
            ],
            icon: const Icon(Icons.flag),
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
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,  
                  vertical: screenHeight * 0.01,   
                ),
                child: TaskCardWidget(
                  task: task,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddEditTaskPage(task: task),
                      ),
                    );
                    context.read<TaskBloc>().add(LoadTasks());
                  },
                  onDelete: () async {
                    final shouldDelete = await showDialog<bool>(
                      context: context,
                      builder: (context) => const ConfirmationDialog(
                        title: 'Confirm Delete',
                        content: 'Are you sure you want to delete this task?',
                      ),
                    );
                    if (shouldDelete == true) {
                      context.read<TaskBloc>().add(DeleteTaskEvent(task.id));
                    }
                  },
                  onCompletedToggle: (val) {
                    final updatedTask = task.copyWith(isCompleted: val ?? false);
                    context.read<TaskBloc>().add(UpdateTaskEvent(updatedTask));
                  },
                ),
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