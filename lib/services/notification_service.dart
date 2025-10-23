// import 'dart:async';
// import 'dart:convert';
// import 'dart:developer';
// import 'dart:io';
// import 'package:device_info_plus/device_info_plus.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:timezone/timezone.dart' as tz;
// import 'package:timezone/data/latest.dart' as tz;
// import 'package:flutter_timezone/flutter_timezone.dart' as tz;
// import '../main.dart';
// import '../model/todo.dart';
// import '../repo/todo_page_repo.dart';
// import '../ui/reminder_screen_ui.dart';
//
// final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
//
// @pragma('vm:entry-point')
// void notificationTapBackground(NotificationResponse response) async {
//   await _initTimeZone();
//
//   final actionId = response.actionId;
//   final payload = jsonDecode(response.payload!);
//   log("Background Action Tapped: $actionId with payload: $payload");
//   // await _stopAlarmSound();
//   if (payload != null && payload.isNotEmpty) {
//     final todo = Todo.fromJson(payload['todo']);
//     final token = payload['token'];
//     if (todo.id != null) {
//       if (actionId == 'complete') {
//         log('Background Todo ID $payload marked as completed.');
//         await NotificationService().cancelNotifications(todo.id!);
//         if (await hasInternet()) {
//           // Online → Update server
//           log('Net is present');
//           await TodoPageRepo.updateTodo(todo.id!, token!);
//         } else {
//           log('Net not present');
//           // Offline → Save for later sync
//           await savePendingActionLocally(todo.id!, token);
//         }
//       } else if (actionId == 'remind_later') {
//         log('Background Rescheduling Todo ID ${todo.id} for later.');
//         await NotificationService().scheduleReminderLater(
//           todos: todo,
//           hour: 16,
//           minute: 30,
//           token: token,
//         );
//       } else if (actionId == 'details') {
//         log('Show details.');
//         // 👇 Launch ReminderScreen
//         navigatorKey.currentState?.push(
//           MaterialPageRoute(
//             builder: (_) => ReminderScreen(todo: todo, token: token),
//           ),
//         );
//       }
//     }
//   }
// }
//
// Future<void> _initTimeZone() async {
//   tz.initializeTimeZones();
//   String currentTimeZone = await tz.FlutterTimezone.getLocalTimezone();
//   if (currentTimeZone == 'Asia/Calcutta') {
//     currentTimeZone = 'Asia/Kolkata';
//   }
//   tz.setLocalLocation(tz.getLocation(currentTimeZone));
// }
//
// Future<void> savePendingActionLocally(int todoId, String token) async {
//   log('Save pending actions locally');
//   final prefs = await SharedPreferences.getInstance();
//   final List<String> pending = prefs.getStringList('pending_updates') ?? [];
//   if (!pending.contains(todoId.toString())) {
//     pending.add(todoId.toString());
//     await prefs.setStringList('pending_updates', pending);
//   }
//   log('Pending raw: $pending');
// }
//
// Future<bool> hasInternet() async {
//   final connectivityResult = await Connectivity().checkConnectivity();
//   return connectivityResult.any((result) => result != ConnectivityResult.none);
// }
//
// class NotificationService {
//   final notificationsPlugin = FlutterLocalNotificationsPlugin();
//   bool _isInitialized = false;
//   // final AudioPlayer _player = AudioPlayer();
//
//   bool get isInitialized => _isInitialized;
//
//   /// Initialize
//   Future<void> init() async {
//     if (_isInitialized) return; //Prevent re-initialization
//
//     //initialize timezone handling
//     tz.initializeTimeZones();
//     String currentTimeZone = await tz.FlutterTimezone.getLocalTimezone();
//     // Normalize deprecated names
//     if (currentTimeZone == 'Asia/Calcutta') {
//       currentTimeZone = 'Asia/Kolkata';
//     }
//     tz.setLocalLocation(tz.getLocation(currentTimeZone));
//
//     /// Initialize Android
//     const AndroidInitializationSettings initializationSettingsAndroid =
//         AndroidInitializationSettings('@mipmap/ic_launcher');
//
//     /// Initialize iOS
//     DarwinInitializationSettings initializationSettingsDarwin =
//         DarwinInitializationSettings(
//           requestAlertPermission: true,
//           requestBadgePermission: true,
//           requestSoundPermission: true,
//         );
//
//     /// Initialize settings
//     InitializationSettings initializationSettings = InitializationSettings(
//       android: initializationSettingsAndroid,
//       iOS: initializationSettingsDarwin,
//     );
//
//     final NotificationAppLaunchDetails? launchDetails =
//         await notificationsPlugin.getNotificationAppLaunchDetails();
//     final bool didLaunchFromNotification =
//         launchDetails?.didNotificationLaunchApp ?? false;
//
//     // Request notification permissions (Android 13+ and iOS)
//     await notificationsPlugin
//         .resolvePlatformSpecificImplementation<
//           AndroidFlutterLocalNotificationsPlugin
//         >()
//         ?.requestNotificationsPermission();
//
//     // 🔹 Request Full-Screen Intent permission
//     await notificationsPlugin
//         .resolvePlatformSpecificImplementation<
//           AndroidFlutterLocalNotificationsPlugin
//         >()
//         ?.requestFullScreenIntentPermission();
//     // 🔹 Request Exact Alarm permission (Android 12+)
//     if (Platform.isAndroid) {
//       final deviceInfo = DeviceInfoPlugin();
//       final androidInfo = await deviceInfo.androidInfo;
//       if (androidInfo.version.sdkInt >= 31) {
//         // Android 12 (API 31) and above require SCHEDULE_EXACT_ALARM permission
//         final status = await Permission.scheduleExactAlarm.status;
//         if (!status.isGranted) {
//           await Permission.scheduleExactAlarm.request();
//         }
//       }
//     }
//
//     /// Initialize
//     await notificationsPlugin.initialize(
//       initializationSettings,
//       // onDidReceiveNotificationResponse: (NotificationResponse response) async {
//       //   // tz.initializeTimeZones();
//       //   // String currentTimeZone = await tz.FlutterTimezone.getLocalTimezone();
//       //   // // Normalize deprecated names
//       //   // if (currentTimeZone == 'Asia/Calcutta') {
//       //   //   currentTimeZone = 'Asia/Kolkata';
//       //   // }
//       //   // tz.setLocalLocation(tz.getLocation(currentTimeZone));
//       //   //
//       //   // final actionId = response.actionId;
//       //   // final payload = jsonDecode(response.payload!);
//       //   // log("Background Action Tapped: $actionId with payload: $payload");
//       //   // if (payload != null && payload.isNotEmpty) {
//       //   //   final todo = Todo.fromJson(payload['todo']);
//       //   //   final token = payload['token'];
//       //   //   if (todo.id != null) {
//       //   //     if (actionId == 'complete') {
//       //   //       log('Background Todo ID $payload marked as completed.');
//       //   //       await NotificationService().cancelNotifications(todo.id!);
//       //   //
//       //   //       final connectivityResult = await Connectivity()
//       //   //           .checkConnectivity();
//       //   //       final hasConnection = connectivityResult.any(
//       //   //         (result) => result != ConnectivityResult.none,
//       //   //       );
//       //   //       log('Connection status: $hasConnection');
//       //   //       if (hasConnection) {
//       //   //         // Online → Update server
//       //   //         await TodoPageRepo.updateTodo(todo.id!, token!);
//       //   //       } else {
//       //   //         // Offline → Save for later sync
//       //   //         await savePendingActionLocally(todo.id!, token);
//       //   //       }
//       //   //     } else if (actionId == 'remind_later') {
//       //   //       log(
//       //   //         'Background Rescheduling Todo ID $payload for 2 minutes later.',
//       //   //       );
//       //   //       await NotificationService().scheduleReminderLater(
//       //   //         todo: todo,
//       //   //         hour: 16,
//       //   //         minute: 30,
//       //   //         token: token,
//       //   //       );
//       //   //     }
//       //   //   }
//       //   // }
//       //   // final payload = response.payload;
//       //   // final actionId = response.actionId;
//       //   // log("Action Tapped: $actionId with payload: $payload");
//       //   // if (payload != null && payload.isNotEmpty) {
//       //   //   final todoId = int.tryParse(payload);
//       //   //   if (todoId != null) {
//       //   //     final context = navigatorKey.currentContext;
//       //   //     if (context != null) {
//       //   //       if (actionId == 'complete') {
//       //   //         log('Todo ID $payload marked as completed.');
//       //   //         context.read<RemindersBloc>().add(
//       //   //           MarkTaskAsCompleted(todoId: todoId),
//       //   //         );
//       //   //       } else if (actionId == 'remind_later') {
//       //   //         log('Rescheduling Todo ID $payload for 2 minutes later.');
//       //   //         context.read<RemindersBloc>().add(RemindLater(todoId: todoId));
//       //   //       }
//       //   //     } else {
//       //   //       log('Navigator context is null');
//       //   //     }
//       //   //   }
//       //   // }
//       //   log('Notification tapped');
//       //   if (response.payload != null && response.payload!.isNotEmpty) {
//       //     final payload = jsonDecode(response.payload!);
//       //     final todo = Todo.fromJson(payload['todo']);
//       //     final token = payload['token'];
//       //     if (response.actionId == 'details' || response.actionId == null) {
//       //       navigatorKey.currentState?.push(
//       //         MaterialPageRoute(
//       //           builder: (_) => ReminderScreen(todo: todo, token: token),
//       //         ),
//       //       );
//       //     }
//       //   }
//       // },
//       onDidReceiveNotificationResponse: (NotificationResponse response) async {
//         log('Notification tapped');
//         // await _stopAlarmSound();
//         if (response.payload != null && response.payload!.isNotEmpty) {
//           final payload = jsonDecode(response.payload!);
//           final token = payload['token'];
//           final scheduledTime = payload['scheduledTime'] != null
//               ? DateTime.parse(payload['scheduledTime']).toLocal()
//               : null;
//           log('Scheduled time: $scheduledTime');
//           // Single Todo
//           if (payload['todo'] != null) {
//             final todo = Todo.fromJson(payload['todo']);
//             navigatorKey.currentState?.push(
//               MaterialPageRoute(
//                 builder: (_) => ReminderScreen(
//                   todo: todo,
//                   token: token,
//                   scheduledTime: scheduledTime,
//                   launchedFromNotification: didLaunchFromNotification,
//                   wasInBackground: lifecycleObserver.wasInBackground,
//                 ),
//               ),
//             );
//           }
//           // Grouped Todos
//           else if (payload['todos'] != null) {
//             final todos = (payload['todos'] as List)
//                 .map((t) => Todo.fromJson(t as Map<String, dynamic>))
//                 .toList();
//             if (todos.isNotEmpty) {
//               navigatorKey.currentState?.push(
//                 MaterialPageRoute(
//                   builder: (_) => ReminderScreen(
//                     todos: todos,
//                     token: token,
//                     scheduledTime: scheduledTime,
//                     launchedFromNotification: didLaunchFromNotification,
//                     wasInBackground: lifecycleObserver.wasInBackground,
//                   ),
//                 ),
//               );
//             }
//           }
//         }
//       },
//       onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
//     );
//
//     _isInitialized = true;
//   }
//
//   // Future<void> _startAlarmSound() async {
//   //   await _player.setReleaseMode(ReleaseMode.loop);
//   //   // 🔔 Make sure you added the same mp3 in assets/sounds and declared in pubspec.yaml
//   //   await _player.play(AssetSource('sounds/mixkit_happy_bells_notification.wav'));
//   // }
//   //
//   // Future<void> _stopAlarmSound() async {
//   //   await _player.stop();
//   // }
//
//   /// Notification details setup
//   NotificationDetails notificationDetails() {
//     final androidDetails = AndroidNotificationDetails(
//       'Reminders_channel_id',
//       'Todo Reminders',
//       channelDescription: 'Reminders for TODO items',
//       channelBypassDnd: true,
//       importance: Importance.max,
//       priority: Priority.high,
//       category: AndroidNotificationCategory.alarm,
//       icon: '@mipmap/ic_launcher',
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction(
//           'details',
//           'View Details',
//           showsUserInterface: true,
//           cancelNotification: true,
//         ),
//         // AndroidNotificationAction('complete', 'Mark as Completed'),
//         // AndroidNotificationAction('remind_later', 'Remind Me Later'),
//       ],
//       fullScreenIntent: true,
//       ongoing: true,
//       playSound: true,
//       sound: RawResourceAndroidNotificationSound('mixkit_happy_bells_notification'),
//       audioAttributesUsage: AudioAttributesUsage.alarm,
//     );
//     final iOSDetails = DarwinNotificationDetails(
//       presentBadge: true,
//       presentBanner: true,
//       presentSound: true,
//       presentAlert: true,
//       // sound: 'alarm_sound.aiff',
//     );
//     return NotificationDetails(android: androidDetails, iOS: iOSDetails);
//   }
//
//   NotificationDetails groupedNotificationDetails(List<String> messages) {
//     final androidDetails = AndroidNotificationDetails(
//       'Reminders_channel_id',
//       'Todo Reminders',
//       channelDescription: 'Reminders for TODO items',
//       styleInformation: InboxStyleInformation(
//         messages,
//         contentTitle: 'You have ${messages.length} reminders',
//         summaryText: 'Tap to view details',
//       ),
//       channelBypassDnd: true,
//       importance: Importance.max,
//       priority: Priority.high,
//       category: AndroidNotificationCategory.alarm,
//       icon: '@mipmap/ic_launcher',
//       actions: <AndroidNotificationAction>[
//         AndroidNotificationAction(
//           'details',
//           'View Details',
//           showsUserInterface: true,
//           cancelNotification: true,
//         ),
//         // AndroidNotificationAction('complete', 'Mark as Completed'),
//         // AndroidNotificationAction('remind_later', 'Remind Me Later'),
//       ],
//       fullScreenIntent: true,
//       ongoing: true,
//       playSound: true,
//       audioAttributesUsage: AudioAttributesUsage.alarm,
//       sound: RawResourceAndroidNotificationSound('mixkit_happy_bells_notification'),
//     );
//     final iOSDetails = DarwinNotificationDetails(
//       presentBadge: true,
//       presentBanner: true,
//       presentSound: true,
//       presentAlert: true,
//       // sound: 'alarm_sound.aiff',
//     );
//     return NotificationDetails(android: androidDetails, iOS: iOSDetails);
//   }
//
//   /// Show an immediate notification
//   Future<void> showReminderNotification(Todo todo) async {
//     return notificationsPlugin.show(
//       todo.id!, // Notification ID
//       'Reminder: ${todo.title}',
//       'Category: ${todo.category}',
//       notificationDetails(),
//       payload: todo.id.toString(),
//     );
//   }
//
//   /// Schedule a notification at specific time
//   Future<void> scheduleReminderLater({
//     // required Todo todo,
//     required Object todos, // Todo or List<Todo>
//     required int hour,
//     required int minute,
//     required String token,
//   }) async {
//     // Get the current date/time in device's local timezone
//     final now = tz.TZDateTime.now(tz.local);
//     final scheduledDate = now.add(const Duration(seconds: 15));
//     // Create a date/time for today at the specified hour/min
//     // final scheduledDate = tz.TZDateTime(
//     //   tz.local,
//     //   now.year,
//     //   now.month,
//     //   now.day,
//     //   hour,
//     //   minute,
//     // );
//
//     // log('Now: $now');
//     // log('Reminder scheduled at: $scheduledDate for Todo ID: ${todo.id}');
//     // String payload = jsonEncode({'todo': todo.toJson(), 'token': token});
//     if (todos is Todo) {
//       // Single Todo
//       log('Reminder scheduled at: $scheduledDate for Todo ID: ${todos.id}');
//       String payload = jsonEncode({'todo': todos.toJson(), 'token': token});
//       await notificationsPlugin.zonedSchedule(
//         todos.id!,
//         'Reminder: ${todos.title}',
//         'Category: ${todos.category}',
//         scheduledDate,
//         notificationDetails(),
//         payload: payload,
//
//         //iOS specific: Use exact time specified
//         // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
//
//         //Android specific: Allow notification while device is in low-power mode
//         androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
//
//         //Make notification repeat daily at same time
//         // matchDateTimeComponents: DateTimeComponents.time,
//       );
//     } else if (todos is List<Todo>) {
//       // List of Todos → Use grouped notification
//       final messages = todos.map((t) => t.title).toList();
//       final payload = jsonEncode({
//         'todos': todos.map((t) => t.toJson()).toList(),
//         'token': token,
//         'scheduledTime': scheduledDate.toIso8601String(),
//       });
//
//       log(
//         'Grouped reminder scheduled at: $scheduledDate for ${todos.length} todos',
//       );
//       await notificationsPlugin.zonedSchedule(
//         0,
//         'You have ${todos.length} reminders',
//         'Tap to view details',
//         scheduledDate,
//         groupedNotificationDetails(messages),
//         payload: payload,
//
//         //iOS specific: Use exact time specified
//         // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
//
//         //Android specific: Allow notification while device is in low-power mode
//         androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
//
//         //Make notification repeat daily at same time
//         // matchDateTimeComponents: DateTimeComponents.time,
//       );
//       // await _startAlarmSound();
//     } else {
//       throw ArgumentError("Parameter 'todos' must be Todo or List<Todo>");
//     }
//     // Schedule the notification
//     // await notificationsPlugin.zonedSchedule(
//     //   todo.id!,
//     //   'Reminder: ${todo.title}',
//     //   'Category: ${todo.category}',
//     //   scheduledDate,
//     //   notificationDetails(),
//     //   // payload: todo.id.toString(),
//     //   payload: payload,
//     //
//     //   //iOS specific: Use exact time specified
//     //   // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
//     //
//     //   //Android specific: Allow notification while device is in low-power mode
//     //   androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
//     //
//     //   //Make notification repeat daily at same time
//     //   // matchDateTimeComponents: DateTimeComponents.time,
//     // );
//   }
//
//   //Cancel all notifications
//   Future<void> cancelNotifications(int id) async {
//     await notificationsPlugin.cancel(id);
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart' as tz;
import '../main.dart';
import '../model/todo.dart';
import '../repo/todo_page_repo.dart';
import '../ui/reminder_screen_ui.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  await _initTimeZone();

  final actionId = response.actionId;
  final payload = jsonDecode(response.payload!);
  print("Background Action Tapped: $actionId with payload: $payload");
  if (payload != null && payload.isNotEmpty) {
    final todo = Todo.fromJson(payload['todo']);
    final token = payload['token'];
    if (todo.id != null) {
      if (actionId == 'complete') {
        log('Background Todo ID $payload marked as completed.');
        await NotificationService().cancelNotifications(todo.id!);
        if (await hasInternet()) {
          // Online → Update server
          log('Net is present');
          await TodoPageRepo.updateTodo(todo.id!, token!);
        } else {
          log('Net not present');
          // Offline → Save for later sync
          await savePendingActionLocally(todo.id!, token);
        }
      } else if (actionId == 'remind_later') {
        log('Background Rescheduling Todo ID ${todo.id} for later.');
        await NotificationService().scheduleReminderLater(
          todos: todo,
          hour: 16,
          minute: 30,
          token: token,
        );
      } else if (actionId == 'details') {
        log('Show details.');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('todo_${todo.id}_handled', true);
        await prefs.remove('todo_${todo.id}_retries'); // reset retry count on success
        await NotificationService().cancelAllRetries(todo.id!);
        // 👇 Launch ReminderScreen
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => ReminderScreen(todo: todo, token: token),
          ),
        );
      }
    }
  }
}

Future<void> _initTimeZone() async {
  tz.initializeTimeZones();
  String currentTimeZone = await tz.FlutterTimezone.getLocalTimezone();
  if (currentTimeZone == 'Asia/Calcutta') {
    currentTimeZone = 'Asia/Kolkata';
  }
  tz.setLocalLocation(tz.getLocation(currentTimeZone));
}

Future<void> savePendingActionLocally(int todoId, String token) async {
  log('Save pending actions locally');
  final prefs = await SharedPreferences.getInstance();
  final List<String> pending = prefs.getStringList('pending_updates') ?? [];
  if (!pending.contains(todoId.toString())) {
    pending.add(todoId.toString());
    await prefs.setStringList('pending_updates', pending);
  }
  log('Pending raw: $pending');
}

Future<bool> hasInternet() async {
  final connectivityResult = await Connectivity().checkConnectivity();
  return connectivityResult.any((result) => result != ConnectivityResult.none);
}

class NotificationService {
  final notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> _baseInit() async {
    if (_isInitialized) return;

    // Timezone setup
    tz.initializeTimeZones();
    String currentTimeZone = await tz.FlutterTimezone.getLocalTimezone();
    if (currentTimeZone == 'Asia/Calcutta') currentTimeZone = 'Asia/Kolkata';
    tz.setLocalLocation(tz.getLocation(currentTimeZone));

    // Platform settings
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await notificationsPlugin.initialize(
      initSettings,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    _isInitialized = true;
  }

  /// UI-side initialization
  Future<void> initForUI() async {
    await _baseInit();

    // Request permissions for Android 13+ and iOS
    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestFullScreenIntentPermission();

    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    // Request exact alarm permission (Android 12+)
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      if (androidInfo.version.sdkInt >= 31) {
        final status = await Permission.scheduleExactAlarm.status;
        if (!status.isGranted) {
          await Permission.scheduleExactAlarm.request();
        }
      }
    }

    // Handle notification tap → open UI
    final NotificationAppLaunchDetails? launchDetails =
    await notificationsPlugin.getNotificationAppLaunchDetails();
    final bool didLaunchFromNotification =
        launchDetails?.didNotificationLaunchApp ?? false;

    notificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        log('Notification tapped');
        print('Scheduled notification with payload: ${response.payload}');
        if (response.payload != null && response.payload!.isNotEmpty) {
          final payload = jsonDecode(response.payload!);
          print('Scheduled notification with payload: $payload');
          final token = payload['token'];
          final scheduledTime = payload['scheduledTime'] != null
              ? DateTime.parse(payload['scheduledTime']).toLocal()
              : null;
          log('Scheduled time: $scheduledTime');
          // Single Todo
          if (payload['todo'] != null) {
            final todo = Todo.fromJson(payload['todo']);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('todo_${todo.id}_handled', true);
            await prefs.remove('todo_${todo.id}_retries'); // reset retry count on success
            await cancelAllRetries(todo.id!);
            navigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (_) => ReminderScreen(
                  todo: todo,
                  token: token,
                  scheduledTime: scheduledTime,
                  launchedFromNotification: didLaunchFromNotification,
                  wasInBackground: lifecycleObserver.wasInBackground,
                ),
              ),
            );
          }
          // Grouped Todos
          else if (payload['todos'] != null) {
            final todos = (payload['todos'] as List)
                .map((t) => Todo.fromJson(t as Map<String, dynamic>))
                .toList();
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('todo_handled', true);
            await prefs.remove('todo_retries'); // reset retry count on success
            await cancelGroupedRetries();
            if (todos.isNotEmpty) {
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (_) => ReminderScreen(
                    todos: todos,
                    token: token,
                    scheduledTime: scheduledTime,
                    launchedFromNotification: didLaunchFromNotification,
                    wasInBackground: lifecycleObserver.wasInBackground,
                  ),
                ),
              );
            }
          }
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  /// Background-only initialization
  Future<void> initForBackground() async {
    await _baseInit();

    final NotificationAppLaunchDetails? launchDetails =
    await notificationsPlugin.getNotificationAppLaunchDetails();
    final bool didLaunchFromNotification =
        launchDetails?.didNotificationLaunchApp ?? false;

    notificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        log('Notification tapped');
        print('Scheduled notification with payload: ${response.payload}');
        if (response.payload != null && response.payload!.isNotEmpty) {
          final payload = jsonDecode(response.payload!);
          print('Scheduled notification with payload: $payload');
          final token = payload['token'];
          final scheduledTime = payload['scheduledTime'] != null
              ? DateTime.parse(payload['scheduledTime']).toLocal()
              : null;
          log('Scheduled time: $scheduledTime');
          // Single Todo
          if (payload['todo'] != null) {
            final todo = Todo.fromJson(payload['todo']);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('todo_${todo.id}_handled', true);
            await prefs.remove('todo_${todo.id}_retries'); // reset retry count on success
            await cancelAllRetries(todo.id!);
            navigatorKey.currentState?.push(
              MaterialPageRoute(
                builder: (_) => ReminderScreen(
                  todo: todo,
                  token: token,
                  scheduledTime: scheduledTime,
                  launchedFromNotification: didLaunchFromNotification,
                  wasInBackground: lifecycleObserver.wasInBackground,
                ),
              ),
            );
          }
          // Grouped Todos
          else if (payload['todos'] != null) {
            final todos = (payload['todos'] as List)
                .map((t) => Todo.fromJson(t as Map<String, dynamic>))
                .toList();
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('todo_handled', true);
            await prefs.remove('todo_retries'); // reset retry count on success
            await cancelGroupedRetries();
            if (todos.isNotEmpty) {
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (_) => ReminderScreen(
                    todos: todos,
                    token: token,
                    scheduledTime: scheduledTime,
                    launchedFromNotification: didLaunchFromNotification,
                    wasInBackground: lifecycleObserver.wasInBackground,
                  ),
                ),
              );
            }
          }
        }
      },
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  /// Initialize
  // Future<void> init() async {
  //   if (_isInitialized) return; //Prevent re-initialization
  //
  //   //initialize timezone handling
  //   tz.initializeTimeZones();
  //   String currentTimeZone = await tz.FlutterTimezone.getLocalTimezone();
  //   // Normalize deprecated names
  //   if (currentTimeZone == 'Asia/Calcutta') {
  //     currentTimeZone = 'Asia/Kolkata';
  //   }
  //   tz.setLocalLocation(tz.getLocation(currentTimeZone));
  //
  //   /// Initialize Android
  //   const AndroidInitializationSettings initializationSettingsAndroid =
  //   AndroidInitializationSettings('@mipmap/ic_launcher');
  //
  //   /// Initialize iOS
  //   const DarwinInitializationSettings initializationSettingsDarwin =
  //   DarwinInitializationSettings(
  //     requestAlertPermission: true,
  //     requestBadgePermission: true,
  //     requestSoundPermission: true,
  //   );
  //
  //   /// Initialize settings
  //   InitializationSettings initializationSettings = InitializationSettings(
  //     android: initializationSettingsAndroid,
  //     iOS: initializationSettingsDarwin,
  //   );
  //
  //   final NotificationAppLaunchDetails? launchDetails =
  //   await notificationsPlugin.getNotificationAppLaunchDetails();
  //   final bool didLaunchFromNotification =
  //       launchDetails?.didNotificationLaunchApp ?? false;
  //
  //   // Request notification permissions (Android 13+ and iOS)
  //   await notificationsPlugin
  //       .resolvePlatformSpecificImplementation<
  //       AndroidFlutterLocalNotificationsPlugin
  //   >()
  //       ?.requestNotificationsPermission();
  //
  //   // 🔹 Request Full-Screen Intent permission
  //   await notificationsPlugin
  //       .resolvePlatformSpecificImplementation<
  //       AndroidFlutterLocalNotificationsPlugin
  //   >()
  //       ?.requestFullScreenIntentPermission();
  //
  //   await notificationsPlugin
  //       .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
  //       ?.requestPermissions(
  //     alert: true,
  //     badge: true,
  //     sound: true,
  //   );
  //
  //   // 🔹 Request Exact Alarm permission (Android 12+)
  //   if (Platform.isAndroid) {
  //     final deviceInfo = DeviceInfoPlugin();
  //     final androidInfo = await deviceInfo.androidInfo;
  //     if (androidInfo.version.sdkInt >= 31) {
  //       // Android 12 (API 31) and above require SCHEDULE_EXACT_ALARM permission
  //       final status = await Permission.scheduleExactAlarm.status;
  //       if (!status.isGranted) {
  //         await Permission.scheduleExactAlarm.request();
  //       }
  //     }
  //   }
  //
  //   /// Initialize
  //   await notificationsPlugin.initialize(
  //     initializationSettings,
  //     // onDidReceiveNotificationResponse: (NotificationResponse response) async {
  //     //   // tz.initializeTimeZones();
  //     //   // String currentTimeZone = await tz.FlutterTimezone.getLocalTimezone();
  //     //   // // Normalize deprecated names
  //     //   // if (currentTimeZone == 'Asia/Calcutta') {
  //     //   //   currentTimeZone = 'Asia/Kolkata';
  //     //   // }
  //     //   // tz.setLocalLocation(tz.getLocation(currentTimeZone));
  //     //   //
  //     //   // final actionId = response.actionId;
  //     //   // final payload = jsonDecode(response.payload!);
  //     //   // log("Background Action Tapped: $actionId with payload: $payload");
  //     //   // if (payload != null && payload.isNotEmpty) {
  //     //   //   final todo = Todo.fromJson(payload['todo']);
  //     //   //   final token = payload['token'];
  //     //   //   if (todo.id != null) {
  //     //   //     if (actionId == 'complete') {
  //     //   //       log('Background Todo ID $payload marked as completed.');
  //     //   //       await NotificationService().cancelNotifications(todo.id!);
  //     //   //
  //     //   //       final connectivityResult = await Connectivity()
  //     //   //           .checkConnectivity();
  //     //   //       final hasConnection = connectivityResult.any(
  //     //   //         (result) => result != ConnectivityResult.none,
  //     //   //       );
  //     //   //       log('Connection status: $hasConnection');
  //     //   //       if (hasConnection) {
  //     //   //         // Online → Update server
  //     //   //         await TodoPageRepo.updateTodo(todo.id!, token!);
  //     //   //       } else {
  //     //   //         // Offline → Save for later sync
  //     //   //         await savePendingActionLocally(todo.id!, token);
  //     //   //       }
  //     //   //     } else if (actionId == 'remind_later') {
  //     //   //       log(
  //     //   //         'Background Rescheduling Todo ID $payload for 2 minutes later.',
  //     //   //       );
  //     //   //       await NotificationService().scheduleReminderLater(
  //     //   //         todo: todo,
  //     //   //         hour: 16,
  //     //   //         minute: 30,
  //     //   //         token: token,
  //     //   //       );
  //     //   //     }
  //     //   //   }
  //     //   // }
  //     //   // final payload = response.payload;
  //     //   // final actionId = response.actionId;
  //     //   // log("Action Tapped: $actionId with payload: $payload");
  //     //   // if (payload != null && payload.isNotEmpty) {
  //     //   //   final todoId = int.tryParse(payload);
  //     //   //   if (todoId != null) {
  //     //   //     final context = navigatorKey.currentContext;
  //     //   //     if (context != null) {
  //     //   //       if (actionId == 'complete') {
  //     //   //         log('Todo ID $payload marked as completed.');
  //     //   //         context.read<RemindersBloc>().add(
  //     //   //           MarkTaskAsCompleted(todoId: todoId),
  //     //   //         );
  //     //   //       } else if (actionId == 'remind_later') {
  //     //   //         log('Rescheduling Todo ID $payload for 2 minutes later.');
  //     //   //         context.read<RemindersBloc>().add(RemindLater(todoId: todoId));
  //     //   //       }
  //     //   //     } else {
  //     //   //       log('Navigator context is null');
  //     //   //     }
  //     //   //   }
  //     //   // }
  //     //   log('Notification tapped');
  //     //   if (response.payload != null && response.payload!.isNotEmpty) {
  //     //     final payload = jsonDecode(response.payload!);
  //     //     final todo = Todo.fromJson(payload['todo']);
  //     //     final token = payload['token'];
  //     //     if (response.actionId == 'details' || response.actionId == null) {
  //     //       navigatorKey.currentState?.push(
  //     //         MaterialPageRoute(
  //     //           builder: (_) => ReminderScreen(todo: todo, token: token),
  //     //         ),
  //     //       );
  //     //     }
  //     //   }
  //     // },
  //     onDidReceiveNotificationResponse: (NotificationResponse response) async {
  //       log('Notification tapped');
  //       print('Scheduled notification with payload: ${response.payload}');
  //       if (response.payload != null && response.payload!.isNotEmpty) {
  //         final payload = jsonDecode(response.payload!);
  //         print('Scheduled notification with payload: $payload');
  //         final token = payload['token'];
  //         final scheduledTime = payload['scheduledTime'] != null
  //             ? DateTime.parse(payload['scheduledTime']).toLocal()
  //             : null;
  //         log('Scheduled time: $scheduledTime');
  //         // Single Todo
  //         if (payload['todo'] != null) {
  //           final todo = Todo.fromJson(payload['todo']);
  //           final prefs = await SharedPreferences.getInstance();
  //           await prefs.setBool('todo_${todo.id}_handled', true);
  //           await prefs.remove('todo_${todo.id}_retries'); // reset retry count on success
  //           await cancelAllRetries(todo.id!);
  //           navigatorKey.currentState?.push(
  //             MaterialPageRoute(
  //               builder: (_) => ReminderScreen(
  //                 todo: todo,
  //                 token: token,
  //                 scheduledTime: scheduledTime,
  //                 launchedFromNotification: didLaunchFromNotification,
  //                 wasInBackground: lifecycleObserver.wasInBackground,
  //               ),
  //             ),
  //           );
  //         }
  //         // Grouped Todos
  //         else if (payload['todos'] != null) {
  //           final todos = (payload['todos'] as List)
  //               .map((t) => Todo.fromJson(t as Map<String, dynamic>))
  //               .toList();
  //           final prefs = await SharedPreferences.getInstance();
  //           await prefs.setBool('todo_handled', true);
  //           await prefs.remove('todo_retries'); // reset retry count on success
  //           await cancelGroupedRetries();
  //           if (todos.isNotEmpty) {
  //             navigatorKey.currentState?.push(
  //               MaterialPageRoute(
  //                 builder: (_) => ReminderScreen(
  //                   todos: todos,
  //                   token: token,
  //                   scheduledTime: scheduledTime,
  //                   launchedFromNotification: didLaunchFromNotification,
  //                   wasInBackground: lifecycleObserver.wasInBackground,
  //                 ),
  //               ),
  //             );
  //           }
  //         }
  //       }
  //     },
  //     onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
  //   );
  //
  //   _isInitialized = true;
  // }

  /// Notification details setup
  NotificationDetails notificationDetails() {
    final sound = 'notification.aiff';
    final androidDetails = AndroidNotificationDetails(
      'Reminders_channel_id',
      'Todo Reminders',
      channelDescription: 'Reminders for TODO items',
      channelBypassDnd: true,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      icon: '@mipmap/ic_launcher',
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'details',
          'View Details',
          showsUserInterface: true,
          cancelNotification: true,
        ),
        // AndroidNotificationAction('complete', 'Mark as Completed'),
        // AndroidNotificationAction('remind_later', 'Remind Me Later'),
      ],
      fullScreenIntent: true,
      ongoing: true,
      playSound: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      sound: RawResourceAndroidNotificationSound('mixkit_happy_bells_notification'),
    );
    final iOSDetails = DarwinNotificationDetails(
        presentBadge: true,
        presentBanner: true,
        presentSound: true,
        presentAlert: true,
        categoryIdentifier: 'TodoActions',
        sound: sound,
        criticalSoundVolume: 0.5,
        interruptionLevel: InterruptionLevel.critical
    );
    return NotificationDetails(android: androidDetails, iOS: iOSDetails);
  }

  NotificationDetails groupedNotificationDetails(List<String> messages) {
    final sound = 'notification.aiff';
    final androidDetails = AndroidNotificationDetails(
      'Reminders_channel_id',
      'Todo Reminders',
      channelDescription: 'Reminders for TODO items',
      styleInformation: InboxStyleInformation(
        messages,
        contentTitle: 'You have ${messages.length} reminders',
        summaryText: 'Tap to view details',
      ),
      channelBypassDnd: true,
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      icon: 'https://upload.wikimedia.org/wikipedia/commons/3/3a/Cat03.jpg',//'@mipmap/ic_launcher',
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          'details',
          'View Details',
          showsUserInterface: true,
          cancelNotification: true,
        ),
        // AndroidNotificationAction('complete', 'Mark as Completed'),
        // AndroidNotificationAction('remind_later', 'Remind Me Later'),
      ],
      fullScreenIntent: true,
      ongoing: true,
      playSound: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      sound: RawResourceAndroidNotificationSound('mixkit_happy_bells_notification'),
    );
    final iOSDetails = DarwinNotificationDetails(
        presentBadge: true,
        presentBanner: true,
        presentSound: true,
        presentAlert: true,
        categoryIdentifier: 'TodoActions',
        sound: sound,
        criticalSoundVolume: 0.5,
        interruptionLevel: InterruptionLevel.critical
    );
    return NotificationDetails(android: androidDetails, iOS: iOSDetails);
  }

  /// Show an immediate notification
  Future<void> showReminderNotification(Todo todo) async {
    return notificationsPlugin.show(
      todo.id!, // Notification ID
      'Reminder: ${todo.title}',
      'Category: ${todo.category}',
      notificationDetails(),
      payload: todo.id.toString(),
    );
  }

  /// Schedule a notification at specific time
  // Future<void> scheduleReminderLater({
  //   // required Todo todo,
  //   required Object todos, // Todo or List<Todo>
  //   required int hour,
  //   required int minute,
  //   required String token,
  // }) async {
  //   // Get the current date/time in device's local timezone
  //   final now = tz.TZDateTime.now(tz.local);
  //   final scheduledDate = now.add(const Duration(seconds: 15));
  //   final prefs = await SharedPreferences.getInstance();
  //   if (todos is Todo) {
  //     // Single Todo
  //     log('Reminder scheduled at: $scheduledDate for Todo ID: ${todos.id}');
  //     String payload = jsonEncode({'todo': todos.toJson(), 'token': token});
  //
  //     print('Scheduled notification with payload: $payload');
  //     await notificationsPlugin.zonedSchedule(
  //       todos.id!,
  //       'Reminder: ${todos.title}',
  //       'Category: ${todos.category}',
  //       scheduledDate,
  //       notificationDetails(),
  //       payload: payload,
  //
  //       //Android specific: Allow notification while device is in low-power mode
  //       androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  //
  //       //Make notification repeat daily at same time
  //       // matchDateTimeComponents: DateTimeComponents.time,
  //     );
  //
  //     // ⏱ Start retry logic after 1 minute
  //     Timer(const Duration(minutes: 1), () async {
  //       final handled = prefs.getBool('todo_${todos.id}_handled') ?? false;
  //
  //       if (!handled) {
  //         int retries = prefs.getInt('todo_${todos.id}_retries') ?? 0;
  //
  //         if (retries < 3) {
  //           retries++;
  //           log('Rescheduling Todo ID ${todos.id} (attempt $retries)...');
  //           print('Rescheduling Todo ID ${todos.id} (attempt $retries)...');
  //           await prefs.setInt('todo_${todos.id}_retries', retries);
  //
  //           await scheduleReminderLater(
  //             todos: todos,
  //             hour: hour,
  //             minute: minute,
  //             token: token,
  //           );
  //         } else {
  //           log('Max retry reached for Todo ID ${todos.id}. Stopping.');
  //           print('Max retry reached for Todo ID ${todos.id}. Stopping.');
  //           await prefs.remove('todo_${todos.id}_retries');
  //         }
  //       } else {
  //         log('Todo ID ${todos.id} handled by user. Clearing retry flags.');
  //         print('Todo ID ${todos.id} handled by user. Clearing retry flags.');
  //         await prefs.remove('todo_${todos.id}_retries');
  //         await prefs.remove('todo_${todos.id}_handled');
  //       }
  //     });
  //   } else if (todos is List<Todo>) {
  //     // List of Todos → Use grouped notification
  //     final messages = todos.map((t) => t.title).toList();
  //     final payload = jsonEncode({
  //       'todos': todos.map((t) => t.toJson()).toList(),
  //       'token': token,
  //       'scheduledTime': scheduledDate.toIso8601String(),
  //     });
  //
  //     print('Scheduled notification with payload: $payload');
  //     print(
  //       'Grouped reminder scheduled at: $scheduledDate for ${todos.length} todos',
  //     );
  //     await notificationsPlugin.zonedSchedule(
  //       0,
  //       'You have ${todos.length} reminders',
  //       'Tap to view details',
  //       scheduledDate,
  //       groupedNotificationDetails(messages),
  //       payload: payload,
  //
  //       //Android specific: Allow notification while device is in low-power mode
  //       androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
  //
  //       //Make notification repeat daily at same time
  //       // matchDateTimeComponents: DateTimeComponents.time,
  //     );
  //     // ⏱️ Start retry logic after 1 minute
  //     Timer(const Duration(minutes: 1), () async {
  //       final handled = prefs.getBool('todo_handled') ?? false;
  //
  //       if (!handled) {
  //         int retries = prefs.getInt('todo_retries') ?? 0;
  //
  //         if (retries < 3) {
  //           retries++;
  //           log('Rescheduling Todo ID (attempt $retries)...');
  //           print('Rescheduling Todo ID (attempt $retries)...');
  //           await prefs.setInt('todo_retries', retries);
  //
  //           await scheduleReminderLater(
  //             todos: todos,
  //             hour: hour,
  //             minute: minute,
  //             token: token,
  //           );
  //         } else {
  //           log('Max retry reached for Todo ID. Stopping.');
  //           print('Max retry reached for Todo ID. Stopping.');
  //           await prefs.remove('todo_retries');
  //         }
  //       } else {
  //         log('Todo ID handled by user. Clearing retry flags.');
  //         print('Todo ID handled by user. Clearing retry flags.');
  //         await prefs.remove('todo_retries');
  //         await prefs.remove('todo_handled');
  //       }
  //     });
  //   } else {
  //     throw ArgumentError("Parameter 'todos' must be Todo or List<Todo>");
  //   }
  // }

  Future<void> scheduleReminderLater({
    required Object todos, // Todo or List<Todo>
    required int hour,
    required int minute,
    required String token,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    for (int i = 0; i < 3; i++) {
      final scheduledDate = now.add(Duration(minutes: (i + 1)));

      String payload;
      int notificationId;

      if (todos is Todo) {
        payload = jsonEncode({
          'todo': todos.toJson(),
          'token': token,
          'scheduledTime': scheduledDate.toIso8601String(),
          'attempt': i + 1,
        });
        notificationId = (todos.id! * 10) + i; // Unique ID per retry
      } else if (todos is List<Todo>) {
        payload = jsonEncode({
          'todos': todos.map((t) => t.toJson()).toList(),
          'token': token,
          'scheduledTime': scheduledDate.toIso8601String(),
          'attempt': i + 1,
        });
        notificationId = i; // IDs 0,1,2 for grouped
      } else {
        throw ArgumentError("Parameter 'todos' must be Todo or List<Todo>");
      }

      log('Scheduling retry #${i + 1} at $scheduledDate with ID: $notificationId');

      await notificationsPlugin.zonedSchedule(
        notificationId,
        todos is Todo
            ? 'Reminder: ${(todos).title}'
            : 'You have ${(todos as List<Todo>).length} reminders',
        'Tap to view details',
        scheduledDate,
        todos is Todo
            ? notificationDetails()
            : groupedNotificationDetails(
          (todos as List<Todo>).map((t) => t.title).toList(),
        ),
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  Future<void> showReminderNotificationFromFCM(Map<String, dynamic> data) async {
    final todo = Todo(
      id: 1,
      title: data['title'] ?? 'Medicine Reminder',
      category: data['body'] ?? data['message'] ?? 'Time to take your medicine',
    );

    await NotificationService().scheduleReminderLater(
      todos: todo,
      hour: 0,
      minute: 0,
      token: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOjIsInVzZXJuYW1lIjoiU2hyaXN0aSIsImlhdCI6MTc2MDUzMjYyMywiZXhwIjoxNzYxMTM3NDIzfQ.AvajFW1pqc6BOBiLf2aXltPg8YPdDn1OKUJDNmq8fkk',
    );
  }

  Future<void> cancelAllRetries(int baseId) async {
    for (int i = 0; i < 3; i++) {
      await notificationsPlugin.cancel((baseId * 10) + i);
    }
  }

  Future<void> cancelGroupedRetries() async {
    for (int i = 0; i < 3; i++) {
      await notificationsPlugin.cancel(i);
    }
  }

  Future<void> cancelNotifications(int id) async {
    await notificationsPlugin.cancel(id);
  }
}
