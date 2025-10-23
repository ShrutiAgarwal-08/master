import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:minimize_flutter_app/minimize_flutter_app.dart';
import '../model/todo.dart';
import '../repo/todo_page_repo.dart';
import '../services/notification_service.dart';

class ReminderScreen extends StatefulWidget {
  final Todo? todo;
  final List<Todo>? todos;
  final String? token;
  final bool launchedFromNotification;
  final bool wasInBackground;
  final DateTime? scheduledTime;

  const ReminderScreen({super.key, this.todo, this.todos, this.token,
    this.launchedFromNotification = false, this.wasInBackground = false, this.scheduledTime})
    : assert(
        todo != null || todos != null,
        'Either todo or todos must be provided',
      );

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  late List<Todo> todoList;

  @override
  void initState() {
    super.initState();
    // If single todo, wrap in list; else use todos list
    todoList = widget.todos ?? [widget.todo!];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Medicine Reminder',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.scheduledTime != null
                      ? TimeOfDay.fromDateTime(widget.scheduledTime!).format(context)
                      : TimeOfDay.now().format(context),
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                // Todo list
                Expanded(
                  child: ListView.builder(
                    itemCount: todoList.length,
                    itemBuilder: (context, index) {
                      final todo = todoList[index];
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          title: Text(
                            todo.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              "Category: ${todo.category}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          trailing: Checkbox(
                            value: todo.completed,
                            onChanged: (val) {
                              setState(() {
                                todo.completed = val ?? false;
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Mark Completed Button: always marks all as completed
                    ElevatedButton(
                      onPressed: () async {
                        for (final todo in todoList) {
                          await NotificationService().cancelNotifications(todo.id!);
                          if (await hasInternet()) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("All tasks marked as completed")),
                            );
                            await TodoPageRepo.updateTodo(todo.id!, widget.token!);
                          } else {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Saving actions locally")),
                            );
                            await savePendingActionLocally(todo.id!, widget.token!);
                          }
                        }
                        if (!context.mounted) return;
                        if (widget.launchedFromNotification) {
                          // App was killed and opened fresh
                          SystemNavigator.pop(); // exit fully
                        } else if (widget.wasInBackground) {
                          // App was in background, just minimize again
                          Navigator.of(context).popUntil((route) => route.isFirst);
                          MinimizeFlutterApp.minimizeApp();
                        } else {
                          // App was already open in foreground
                          Navigator.of(context).pop();
                        }
                        // Navigator.of(context).pop();
                      },
                      child: const Text("Mark Completed"),
                    ),

                    const SizedBox(width: 16),

                    // Remind Later Button: mixed behavior
                    ElevatedButton(
                      onPressed: () async {
                        final checkedTodos = todoList.where((t) => t.completed).toList();
                        final uncheckedTodos = todoList.where((t) => !t.completed).toList();

                        if (checkedTodos.isEmpty) {
                          // No checkboxes selected → all go for "remind later" as one grouped notification
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("All tasks scheduled for later")),
                          );
                          await NotificationService().scheduleReminderLater(
                            todos: todoList,
                            hour: DateTime.now().hour,
                            minute: DateTime.now().minute + 5,
                            token: widget.token ?? "",
                          );
                        } else {
                          // Some tasks checked → mark checked as completed, unchecked go for remind later
                          for (final todo in checkedTodos) {
                            await NotificationService().cancelNotifications(todo.id!);
                            if (await hasInternet()) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Selected tasks marked as completed")),
                              );
                              await TodoPageRepo.updateTodo(todo.id!, widget.token!);
                            } else {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Saving actions locally")),
                              );
                              await savePendingActionLocally(todo.id!, widget.token!);
                            }
                          }

                          if (uncheckedTodos.isNotEmpty) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Remaining tasks scheduled for later")),
                            );
                            await NotificationService().scheduleReminderLater(
                              todos: uncheckedTodos,
                              hour: DateTime.now().hour,
                              minute: DateTime.now().minute + 5,
                              token: widget.token ?? "",
                            );
                          }
                        }
                        if (!context.mounted) return;
                        if (widget.launchedFromNotification) {
                          // If app was launched fresh from a notification
                          Navigator.of(context).pop(); // close ReminderScreen
                          SystemNavigator.pop();       // exit app fully
                        } else if (widget.wasInBackground) {
                          // If app was already running in background
                          Navigator.of(context).pop(); // close ReminderScreen only
                          MinimizeFlutterApp.minimizeApp();
                        } else {
                          // If app was open in foreground
                          Navigator.of(context).pop(); // normal pop
                        }
                        // if (widget.launchedFromNotification) {
                        //   // App was killed and opened fresh
                        //   SystemNavigator.pop(); // exit fully
                        // } else if (widget.wasInBackground) {
                        //   // App was in background, just minimize again
                        //   Navigator.of(context).popUntil((route) => route.isFirst);
                        //   MinimizeFlutterApp.minimizeApp();
                        // } else {
                        //   // App was already open in foreground
                        //   Navigator.of(context).pop();
                        // }
                        // Navigator.of(context).pop();
                      },
                      child: const Text("Remind Later"),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      );
  }
}
