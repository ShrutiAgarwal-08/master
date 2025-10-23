import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:todo_bloc_app/app/routes/route_generator.dart';
import 'package:todo_bloc_app/ui/onboarding_page_ui.dart';
import '../model/todo.dart';
import '../services/notification_service.dart';
import '../ui/reminder_screen_ui.dart';
import '../ui/splash_screen_ui.dart';

// class ToDoApp extends StatelessWidget {
//   const ToDoApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'ToDo App',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//       ),
//       debugShowCheckedModeBanner: false,
//       navigatorKey: navigatorKey,
//       initialRoute: AppRoutes.splash,
//       onGenerateRoute: RouteGenerator.generateRoute,
//     );
//   }
// }
// class ToDoApp extends StatelessWidget {
//   final String? initialPayload;
//
//   const ToDoApp({super.key, this.initialPayload});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'ToDo App',
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//       ),
//       debugShowCheckedModeBanner: false,
//       navigatorKey: navigatorKey,
//       initialRoute: initialPayload != null
//           ? AppRoutes.reminder
//           : AppRoutes.splash,
//       onGenerateRoute: (settings) {
//         if (settings.name == AppRoutes.reminder && initialPayload != null) {
//           final data = jsonDecode(initialPayload!);
//           final token = data['token'];
//
//           if (data['todo'] != null) {
//             final todo = Todo.fromJson(data['todo']);
//             return MaterialPageRoute(
//               builder: (_) => ReminderScreen(todo: todo, token: token),
//             );
//           } else if (data['todos'] != null) {
//             final todos = (data['todos'] as List)
//                 .map((t) => Todo.fromJson(t as Map<String, dynamic>))
//                 .toList();
//             return MaterialPageRoute(
//               builder: (_) => ReminderScreen(todos: todos, token: token),
//             );
//           }
//         }
//         return RouteGenerator.generateRoute(settings);
//       },
//     );
//   }
// }
class ToDoApp extends StatelessWidget {
  final String? initialPayload;
  final bool seenOnBoarding;

  const ToDoApp({super.key, this.initialPayload, required this.seenOnBoarding});

  @override
  Widget build(BuildContext context) {
    Widget homeWidget;

    if (initialPayload != null) {
      final data = jsonDecode(initialPayload!);
      final token = data['token'];

      if (data['todo'] != null) {
        final todo = Todo.fromJson(data['todo']);
        homeWidget = ReminderScreen(todo: todo, token: token, launchedFromNotification: true,);
      } else if (data['todos'] != null) {
        final todos = (data['todos'] as List)
            .map((t) => Todo.fromJson(t as Map<String, dynamic>))
            .toList();
        homeWidget = ReminderScreen(todos: todos, token: token, launchedFromNotification: true,);
      } else {
        homeWidget = seenOnBoarding ? const SplashScreen() : const OnBoardingScreen();
        // homeWidget = SplashScreen();
      }
    } else {
      homeWidget = seenOnBoarding ? const SplashScreen() : const OnBoardingScreen();
    }

    return MaterialApp(
      title: 'ToDo App',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      home: homeWidget,
      onGenerateRoute: RouteGenerator.generateRoute,
    );
  }
}

