import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:todo_bloc_app/ui/add_edit_todo_page_ui.dart';
import 'package:todo_bloc_app/ui/login_page_ui.dart';
import 'package:todo_bloc_app/ui/multi_form_ui.dart';
import 'package:todo_bloc_app/ui/splash_screen_ui.dart';
import 'package:todo_bloc_app/ui/user_profile_form_ui.dart';

import '../../model/todo.dart';
import '../../services/pedometer_service.dart';
import '../../services/phone_usage_access.dart';
import '../../services/sleep_tracker.dart';
import '../../ui/category_wise_todo_page_ui.dart';
import '../../ui/todo_page_ui.dart';
import '../../ui/signup_page_ui.dart';
import 'app_routes.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => SplashScreen());
      case AppRoutes.signUp:
        return MaterialPageRoute(builder: (_) => SignUpPage());
      case AppRoutes.login:
        // final userId = settings.arguments as int;
        return MaterialPageRoute(builder: (_) => LoginPage());
      case AppRoutes.todoDashboard:
        final args =
            settings.arguments as Map<String, dynamic>; // Expecting username
        final username = args['username'] ?? ''; // Expecting username
        final token = args['token'] ?? '';
        final id = int.parse(args['id'].toString());
        log('Received Token: $token');
        log('Received id: $id');
        log('Received username: $username');
        return MaterialPageRoute(
          builder: (_) =>
              ToDoPage(username: username, token: token, userId: id),
        );
      case AppRoutes.categoryWiseTodo:
        final args = settings.arguments as Map<String, dynamic>;
        final category = args['category'];
        final todos = (args['todos'] as List<dynamic>)
            .map((t) => Todo.fromJson(t))
            .toList();
        return MaterialPageRoute(
          builder: (_) =>
              CategoryWiseTodoPage(category: category, todos: todos),
        );
      case AppRoutes.addEditToDo:
        final args = settings.arguments as Map<String, dynamic>;
        final categories = args['categories'] as List<String>;
        final token = args['token'] ?? '';
        return MaterialPageRoute(
          builder: (_) =>
              AddEditTodoScreen(categories: categories, token: token),
        );
      case AppRoutes.multiForm:
        final args = settings.arguments as Map<String, dynamic>;
        final token = args['token'] ?? '';
        final username = args['username'] ?? '';
        final id = int.parse(args['id'].toString());
        log('Received Token: $token');
        log('Received Username: $username');
        log('Received id: $id');
        return MaterialPageRoute(
          builder: (_) =>
              MultiFormScreen(userId: id, token: token, username: username),
        );
      case AppRoutes.userProfile:
        return MaterialPageRoute(builder: (_) => UserProfile());
      case AppRoutes.phoneUsage:
        return MaterialPageRoute(builder: (_) => PhoneUsageAccess());
      case AppRoutes.stepsCount:
        return MaterialPageRoute(builder: (_) => PedometerPage());
      case AppRoutes.sleepTracker:
        return MaterialPageRoute(builder: (_) => SleepTrackerPage());
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) {
        return Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: const Center(child: Text('Page Not Found')),
        );
      },
    );
  }
}
