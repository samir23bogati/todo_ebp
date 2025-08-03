import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/task.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import 'package:ebp_todoapp/presentation/widgets/exports.dart';



class AddEditTaskPage extends StatefulWidget {
  final Task? task;
  const AddEditTaskPage({super.key, this.task});

  @override
  State<AddEditTaskPage> createState() => _AddEditTaskPageState();
}

class _AddEditTaskPageState extends State<AddEditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  String? _description;
  late String _priority;
  DateTime? _dueDate;

  final List<String> priorities = ['High', 'Medium', 'Low'];

  @override
  void initState() {
    super.initState();
    _title = widget.task?.title ?? '';
    _description = widget.task?.description;
    _priority = widget.task?.priority ?? 'Medium';
    _dueDate = widget.task?.dueDate;
  }

  Future<void> _selectDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      _formKey.currentState?.save();

      final task = Task(
        id: widget.task?.id ?? const Uuid().v4(),
        title: _title,
        description: _description,
        isCompleted: widget.task?.isCompleted ?? false,
        createdAt: widget.task?.createdAt ?? DateTime.now(),
        dueDate: _dueDate,
        priority: _priority,
      );

      final bloc = context.read<TaskBloc>();
      if (widget.task == null) {
        bloc.add(AddTaskEvent(task));
      } else {
        bloc.add(UpdateTaskEvent(task));
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
  final screenHeight = MediaQuery.of(context).size.height;
  final labelFontSize = screenWidth * 0.045;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
      ),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.05,
            vertical: screenHeight * 0.02,
          ),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.03,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ResponsiveInputContainer(
                      child: TextFormField(
                        initialValue: _title,
                        style: TextStyle(fontSize: labelFontSize),
                        decoration: InputDecoration(
                          labelText: 'Title *',
                          labelStyle: TextStyle(fontSize: labelFontSize),
                          border: InputBorder.none,
                        ),
                        validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
                        onSaved: (value) => _title = value!.trim(),
                      ),
                    ),

                    const ResponsiveVerticalSpace(0.02),

                    ResponsiveInputContainer(
                      child: TextFormField(
                        initialValue: _description,
                        style: TextStyle(fontSize: labelFontSize * 0.9),
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          labelStyle: TextStyle(fontSize: labelFontSize),
                          border: InputBorder.none,
                        ),
                        onSaved: (value) => _description = value?.trim(),
                      ),
                    ),

                    const ResponsiveVerticalSpace(0.02),

                    ResponsiveInputContainer(
                      child: DropdownButtonFormField<String>(
                        value: _priority,
                        decoration: InputDecoration(
                          labelText: 'Priority',
                          labelStyle: TextStyle(fontSize: labelFontSize),
                          border: InputBorder.none,
                        ),
                        items: priorities
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p, style: TextStyle(fontSize: labelFontSize)),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _priority = val);
                        },
                      ),
                    ),

                    const ResponsiveVerticalSpace(0.03),

                    ResponsiveInputContainer(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _dueDate == null
                                  ? 'No due date selected'
                                  : 'Due: ${_dueDate!.toLocal().toString().split(' ')[0]}',
                              style: TextStyle(fontSize: labelFontSize * 0.9),
                            ),
                          ),
                          TextButton(
                            onPressed: _selectDueDate,
                            child: Text(
                              'Select Due Date',
                              style: TextStyle(fontSize: labelFontSize),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const ResponsiveVerticalSpace(0.04),

                    ResponsiveButton(
                      label: widget.task == null ? 'Add Task' : 'Save Changes',
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}