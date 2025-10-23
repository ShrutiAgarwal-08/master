import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_bloc_app/bloc/category_page/category_page_bloc.dart';
import 'package:todo_bloc_app/bloc/custom/permissions_page/permissions_page_bloc.dart';
import 'package:todo_bloc_app/bloc/login_page/login_page_bloc.dart';
import 'package:todo_bloc_app/bloc/multi_form/multi_form_bloc.dart';
import 'package:todo_bloc_app/bloc/user_profile_page/user_profile_page_bloc.dart';
import 'package:todo_bloc_app/bloc/userinfo_page/userinfo_page_bloc.dart';
import 'package:todo_bloc_app/services/notification_service.dart';
import 'package:todo_bloc_app/ui/reminder_screen_ui.dart';
import 'package:todo_bloc_app/utils/app_lifecycle_observer.dart';

import 'app/app.dart';
import 'bloc/custom/reminders_page/reminders_bloc.dart';
import 'bloc/signup_page/signup_page_bloc.dart';
import 'bloc/stepper/stepper_bloc.dart';
import 'bloc/todo_page/todo_page_bloc.dart';
import 'model/todo.dart';

final lifecycleObserver = AppLifecycleObserver();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  final notificationService = NotificationService();
  await notificationService.initForBackground();

  print('Background message received: ${message.messageId}');
  print('Background message data: ${message.data}');

  await notificationService.showReminderNotificationFromFCM(message.data);
}

void main() async {
  runZonedGuarded(() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = NotificationService();
  await notificationService.initForUI();

  await Firebase.initializeApp();
  // Pass all uncaught errors to Crashlytics
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Foreground messages
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('onMessage: ${message.data}');
    NotificationService().showReminderNotificationFromFCM(message.data);
  });

  // User tapped notification when app is background (but running)
  // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //   print('onMessageOpenedApp: ${message.data}');
  //   NotificationService().showReminderNotificationFromFCM(message.data);
  // });
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print('onMessageOpenedApp: ${message.data}');
    if (message.data.isNotEmpty) {
      final payload = jsonEncode(message.data);
      try {
        final data = jsonDecode(payload) as Map<String, dynamic>;
        final token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOjIsInVzZXJuYW1lIjoiU2hyaXN0aSIsImlhdCI6MTc2MDYwNDI1MSwiZXhwIjoxNzYxMjA5MDUxfQ.XgeD1XTWiExmrjdffNzq2Q5ZW8idWs-56drzGDmO7Og';
        if (data['todo'] != null) {
          final todo = Todo.fromJson(data['todo']);
          navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => ReminderScreen(todo: todo, token: token)),
          );
        } else if (data['todos'] != null) {
          final todos = (data['todos'] as List)
              .map((t) => Todo.fromJson(t as Map<String, dynamic>))
              .toList();
          navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => ReminderScreen(todos: todos, token: token)),
          );
        }
      } catch (e) {
        print('onMessageOpenedApp parse error: $e');
      }
    }
  });

  // If app launched by tapping an FCM notification (terminated -> started by tap)
  String? initialPayloadFromFCM;
  final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  if (initialMessage != null && initialMessage.data.isNotEmpty) {
    // Prefer using the FCM data payload directly as the initial payload
    initialPayloadFromFCM = jsonEncode(initialMessage.data);
    print('App launched from FCM (terminated) with data: ${initialMessage.data}');
  }

  // final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  // if (initialMessage != null) {
  //     NotificationService().showReminderNotificationFromFCM(initialMessage.data);
  // }

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // 🔹 Check if app was launched from a notification
  final details = await notificationService.notificationsPlugin
      .getNotificationAppLaunchDetails();

  String? initialPayload;
  if (details?.didNotificationLaunchApp ?? false) {
    initialPayload = details!.notificationResponse?.payload;
  } else {
    // Fallback to FCM initial message data (if any)
    initialPayload = initialPayloadFromFCM;
  }

  // 🔹 Check onboarding flag
  final prefs = await SharedPreferences.getInstance();
  final seenOnboarding = prefs.getBool('seenOnboarding') ?? false;

  WidgetsBinding.instance.addObserver(lifecycleObserver);

  HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory((await getApplicationDocumentsDirectory()).path));

    String? token = await FirebaseMessaging.instance.getToken();
    print('FCM Token: $token');

    prefs.setString('fcm_token', token!);
    runApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => PermissionsPageBloc()),
          BlocProvider(create: (_) => RemindersBloc()),
          BlocProvider(create: (_) => SignUpPageBloc()),
          BlocProvider(create: (_) => LoginPageBloc()),
          BlocProvider(create: (_) => TodoPageBloc()),
          BlocProvider(create: (_) => CategoryPageBloc()),
          BlocProvider(create: (_) => UserinfoPageBloc()),
          BlocProvider(create: (_) => MultiFormBloc()),
          BlocProvider(create: (_) => UserProfilePageBloc()),
          BlocProvider(create: (_) => SetPreferencesPageBloc()),
          BlocProvider(create: (_) => StepperBloc()),
        ],
        child: ToDoApp(initialPayload: initialPayload, seenOnBoarding: seenOnboarding,),
      ),
    );
  }, (error, stackTrace) {
    FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: true);
  });
}

