import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/todo_page/todo_page_bloc.dart';
import '../model/todo.dart';
import '../utils/app_utils.dart';

class AddEditTodoScreen extends StatefulWidget {
  final List<String> categories;
  final String token;
  const AddEditTodoScreen({super.key, required this.categories, required this.token});

  @override
  State<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends State<AddEditTodoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _dueDate = DateTime.now();
  TimeOfDay _dueTime = TimeOfDay.now();
  String _categoryId = '';

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2001),
      lastDate: DateTime(2101),
    );
    if(picked != null && picked != _dueDate) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
        context: context,
        initialTime: _dueTime
    );
    if(picked != null && picked != _dueTime) {
      setState(() {
        _dueTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final addTodoBloc = context.read<TodoPageBloc>();
    return Scaffold(
      appBar: AppBar(title: const Text('Add/Edit Todo'), backgroundColor: Colors.purple[200],),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value!.isEmpty ? 'Enter a title' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              SizedBox(
                height: 10,
              ),
              InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Due Date'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(AppDateUtils.formatDateTime(_dueDate, 'yyyy-MM-dd')),
                          const Icon(Icons.calendar_today),
                        ],
                      )
                  )
              ),
              SizedBox(
                height: 10,
              ),
              InkWell(
                  onTap: () => _selectTime(context),
                  child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Due Time'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(_dueTime.format(context)),
                          const Icon(Icons.access_time),
                        ],
                      )
                  )
              ),
              DropdownButtonFormField<String>(
                value: _categoryId.isNotEmpty ? _categoryId : null,
                items: widget.categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _categoryId = newValue ?? '';
                  });
                },
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              SizedBox(
                height: 20,
              ),
              ElevatedButton(
                onPressed: () {
                  if(_formKey.currentState!.validate()) {
                    DateTime combinedDueDate = DateTime(
                        _dueDate.year,
                        _dueDate.month,
                        _dueDate.day,
                        _dueTime.hour,
                        _dueTime.minute
                    );
                    final todo = Todo(
                        title: _titleController.text,
                        description: _descriptionController.text,
                        dueDate: combinedDueDate,
                        category: _categoryId,
                        // userId: 2,
                    );
                    addTodoBloc.add(AddToDoButtonPressed(todo: todo, token: widget.token));
                    // Provider.of<TodoController>(context, listen: false).addTodo(todo);
                    Navigator.pop(context, true);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Save'),
              )
            ],
          ),
        ),
      ),
    );
  }
}