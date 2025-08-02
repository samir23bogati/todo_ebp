import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/models/task_model.dart';
import 'data/datasources/task_local_data_source.dart';
import 'data/repositories/task_repository_impl.dart';
import 'domain/usecases/get_tasks.dart';
import 'domain/usecases/add_task.dart';
import 'domain/usecases/update_task.dart';
import 'domain/usecases/delete_task.dart';
import 'presentation/bloc/task_bloc.dart';
import 'presentation/bloc/task_event.dart';
import 'presentation/pages/task_list_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(TaskModelAdapter());

  final box = await Hive.openBox<TaskModel>('tasks');

  final localDataSource = TaskLocalDataSourceImpl(box);
  final repository = TaskRepositoryImpl(localDataSource);

  runApp(
    MyApp(
      taskBloc: TaskBloc(
        getTasks: GetTasks(repository),
        addTask: AddTask(repository),
        updateTask: UpdateTask(repository),
        deleteTask: DeleteTask(repository),
      )..add(LoadTasks()),
    ),
  );
}

class MyApp extends StatelessWidget {
  final TaskBloc taskBloc;
  const MyApp({super.key, required this.taskBloc});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: taskBloc,
      child: MaterialApp(
        title: 'TODO App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.light().copyWith(
          primaryColor: Colors.blue,
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.blue,
          ),
        ),
        darkTheme: ThemeData.dark().copyWith(
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.tealAccent,
          ),
        ),
        themeMode: ThemeMode.system,
        home: const TaskListPage(),
      ),
    );
  }
}
