import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:detector_blur_image/blur_detector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:todo_bloc_app/app/routes/app_routes.dart';
import 'package:todo_bloc_app/bloc/category_page/category_page_bloc.dart';
import 'package:todo_bloc_app/bloc/custom/permissions_page/permissions_page_bloc.dart';
import 'package:todo_bloc_app/repo/todo_page_repo.dart';
import '../utils/current_location_map.dart';

class ToDoPage extends StatefulWidget {
  final int userId;
  final String username;
  final String token;

  const ToDoPage({
    super.key,
    required this.username,
    required this.token,
    required this.userId,
  });

  @override
  State<ToDoPage> createState() => _TodoPageUiState();
}

class _TodoPageUiState extends State<ToDoPage> {
  // Key to capture a screenshot of the widget.
  final GlobalKey _globalKey = GlobalKey();

  late final StreamSubscription _connectivitySub;
  final List<String> categories = [
    'All',
    'Work',
    'Personal',
    'Shopping',
    'Study',
    'Home',
    'Learning',
    'Travel',
    'Fitness',
  ];

  @override
  void initState() {
    super.initState();
    _connectivitySub = Connectivity().onConnectivityChanged.listen((status) {
      final hasConnection = status.any(
        (result) => result != ConnectivityResult.none,
      );
      log("Connection: $hasConnection, Time: ${DateTime.now()}");
      if (hasConnection) {
        syncPendingActions();
      }
    });

    context.read<CategoryPageBloc>().add(
      FetchTodos(widget.userId, widget.token),
    );
  }

  Future<void> syncPendingActions() async {
    log('Entered this function');
    final prefs = await SharedPreferences.getInstance();

    final pending = List<String>.from(
      prefs.getStringList('pending_updates') ?? [],
    );
    log('ALL PREFS after: ${prefs.getKeys()}');
    log('Pending raw after: $pending');

    if (pending.isEmpty) {
      log('No pending actions found, skipping sync.');
      return;
    }

    final toRemove = <String>[];
    for (var idStr in pending) {
      final id = int.parse(idStr);
      try {
        final response = await TodoPageRepo.updateTodo(id, widget.token);
        if (response.message == "Todo marked as completed") {
          toRemove.add(idStr);
        }
      } catch (e) {
        log("Failed to sync todo $id: $e");
      }
    }

    if (toRemove.isNotEmpty) {
      pending.removeWhere(toRemove.contains);
      await prefs.setStringList('pending_updates', pending);
      log('Updated pending list after sync: $pending');
    }
  }

  @override
  void dispose() {
    _connectivitySub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissionBloc = context.read<PermissionsPageBloc>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('ToDo App'),
        backgroundColor: Colors.purple[200],
        actions: [
          BlocListener<PermissionsPageBloc, PermissionsPageState>(
            listener: (context, state) async {
              if (state is PermissionsGranted) {
                if (state.permissionType == PermissionType.camera) {
                  final pickedFile = await ImagePicker().pickImage(
                    source: ImageSource.camera,
                  );
                  if (!context.mounted) return;
                  if (pickedFile != null) {
                    final imageFile = File(pickedFile.path);
                    final isImageClear = await BlurRadio.evaluateImageQuality(
                      acceptableBlurThreshold: 70,
                      imagePath: pickedFile.path,
                    );
                    if (!context.mounted) return;
                    if (!isImageClear) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Image quality is not clear, Retake!!"),
                        ),
                      );
                      return;
                    }

                    final bytes = await imageFile.readAsBytes();
                    final uniqueFileName =
                        'todoapp_${DateTime.now().millisecondsSinceEpoch}.jpg';
                    final result = await SaverGallery.saveImage(
                      bytes,
                      fileName: uniqueFileName,
                      skipIfExists: false,
                    );
                    if (!context.mounted) return;
                    if (result.isSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Image saved to gallery!")),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Failed: ${result.errorMessage}"),
                        ),
                      );
                    }
                  }
                } else if (state.permissionType == PermissionType.location) {
                  bool serviceEnabled =
                      await Geolocator.isLocationServiceEnabled();
                  if (!serviceEnabled) {
                    await Geolocator.openLocationSettings();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Please enable location services'),
                      ),
                    );
                    return;
                  }

                  LocationPermission permission =
                      await Geolocator.checkPermission();
                  if (!context.mounted) return;
                  if (permission == LocationPermission.deniedForever) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Location permission permanently denied'),
                      ),
                    );
                    return;
                  }

                  final position = await Geolocator.getCurrentPosition(
                    desiredAccuracy: LocationAccuracy.high,
                  );
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CurrentLocationMapScreen(
                        latitude: position.latitude,
                        longitude: position.longitude,
                      ),
                    ),
                  );
                }
              } else if (state is PermissionsDenied) {
                switch (state.permissionType) {
                  case PermissionType.camera:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Camera Permission denied')),
                    );
                    break;
                  case PermissionType.location:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Location Permission denied')),
                    );
                    break;
                  default:
                    break;
                }
              } else if (state is PermissionsDeniedPermanently) {
                switch (state.permissionType) {
                  case PermissionType.camera:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Camera permission permanently denied'),
                        action: SnackBarAction(
                          label: 'Settings',
                          onPressed: () => openAppSettings(),
                        ),
                      ),
                    );
                    break;
                  case PermissionType.location:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Location permission permanently denied'),
                        action: SnackBarAction(
                          label: 'Settings',
                          onPressed: () => openAppSettings(),
                        ),
                      ),
                    );
                    // Geolocator.openLocationSettings();
                    break;
                  default:
                    break;
                }
              }
            },
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.camera_alt, color: Colors.black),
                  onPressed: () {
                    permissionBloc.add(
                      RequestPermission(PermissionType.camera),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.location_on, color: Colors.black),
                  onPressed: () {
                    permissionBloc.add(
                      RequestPermission(PermissionType.location),
                    );
                  },
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.multiForm,
                arguments: {
                  'token': widget.token,
                  'username': widget.username,
                  'id': widget.userId,
                },
              );
            },
            icon: Icon(Icons.person, color: Colors.black),
          ),
          // ),
          //     PopupMenuButton<String>(
          //       onSelected: (value) {
          //         if (value == 'Camera') {
          //           permissionBloc.add(RequestCameraPermission());
          //         } else if (value == 'Maps') {
          //           permissionBloc.add(RequestLocationPermission());
          //         }
          //       },
          //       itemBuilder: (BuildContext context) =>
          //       [
          //         const PopupMenuItem(value: 'Camera', child: Text('Camera')),
          //         const PopupMenuItem(value: 'Maps', child: Text('Maps')),
          //       ],
          //     ),
          //   // ),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: Colors.purple[200],
          child: ListView(
            children: [
              DrawerHeader(
                padding: EdgeInsets.zero,
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.all(5),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        // backgroundImage: Icon(Icons.person),
                      ),
                      SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(widget.username, style: TextStyle(fontSize: 20)),
                          Text(
                            'Working Professional',
                            style: TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.person),
                title: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      AppRoutes.userProfile,
                    );
                  },
                  child: const Text('Profile'),
                ),
              ),
              ListTile(
                leading: Icon(Icons.hotel),
                title: InkWell(onTap: (){
                  Navigator.pop(context);
                  Navigator.pushNamed(context, AppRoutes.sleepTracker);
                }, child: const Text('Sleep Tracker')),
              ),
              ListTile(
                leading: Icon(Icons.directions_walk),
                title: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.stepsCount);
                  },
                  child: const Text('Steps Count'),
                ),
              ),
              ListTile(
                leading: Icon(Icons.health_and_safety),
                title: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRoutes.phoneUsage);
                  },
                  child: const Text('Digital Wellbeing'),
                ),
              ),
              ListTile(
                leading: Icon(Icons.upload),
                title: const Text('Upload'),
              ),
              ListTile(
                leading: Icon(Icons.notifications_active),
                title: InkWell(
                  onTap: () {
                    context.read<CategoryPageBloc>().add(
                      OnDemandFetchTodos(widget.userId, widget.token),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Reminders scheduled")),
                    );
                    Navigator.pop(context);
                    // NotificationService().scheduleReminderLater(todo: todo, hour: 12, minute: 23, token: widget.token);
                  },
                  child: const Text('Reminders'),
                ),
              ),
              ListTile(
                leading: Icon(Icons.settings),
                title: InkWell(onTap: () {}, child: const Text('Settings')),
              ),
              Divider(),
              ListTile(leading: Icon(Icons.share), title: const Text('Share')),
              ListTile(
                leading: Icon(Icons.phone),
                title: const Text('Contact Us'),
              ),
              ListTile(
                leading: InkWell(
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.remove('token');
                    await prefs.remove('userID');
                    await prefs.remove('username');
                    if (!context.mounted) return;
                    Navigator.pushNamed(context, AppRoutes.login);
                  },
                  child: Icon(Icons.logout),
                ),
                title: const Text('Log Out'),
              ),
            ],
          ),
        ),
      ),

      body: RepaintBoundary(
        key: _globalKey,
        child: BlocBuilder<CategoryPageBloc, CategoryPageState>(
          builder: (context, state) {
            if (state is CategoryPageSuccess) {
              final todoList = state.todos;
              return GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1,
                padding: const EdgeInsets.all(8),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: List.generate(categories.length, (index) {
                  final category = categories[index];

                  // Filter todos per category
                  final filteredTodos = category == 'All'
                      ? todoList
                      : todoList
                            .where((todo) => todo.category == category)
                            .toList();
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    color: Colors.grey[300],
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.categoryWiseTodo,
                          arguments: {
                            'category': category,
                            'todos': filteredTodos
                                .map((t) => t.toJson())
                                .toList(),
                          },
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Align(
                              alignment: Alignment.topLeft,
                              child: Icon(
                                getIconForCategory(category),
                                size: 40,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Text(
                              category,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text('${filteredTodos.length} Tasks'),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            } else if (state is CategoryPageLoading) {
              // return GridView.count(
              //   crossAxisCount: 2,
              //   childAspectRatio: 1,
              //   padding: const EdgeInsets.all(8),
              //   mainAxisSpacing: 8,
              //   crossAxisSpacing: 8,
              //   children: List.generate(8, (index) {
              //     return Shimmer.fromColors(
              //       baseColor: Colors.grey[300]!,
              //       highlightColor: Colors.grey[100]!,
              //       child: Container(
              //         decoration: BoxDecoration(
              //           color: Colors.white,
              //           borderRadius: BorderRadius.circular(4),
              //         ),
              //       ),
              //     );
              //   }),
              // );
              // return Center(child: CircularProgressIndicator());
              //}
              return GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1,
                padding: const EdgeInsets.all(8),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: List.generate(categories.length, (index) {
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Icon placeholder
                            Align(
                              alignment: Alignment.topLeft,
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors
                                      .grey, // keep opaque, shimmer applies mask
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Title placeholder
                            Container(
                              width: 100,
                              height: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 8),

                            // Subtitle placeholder
                            Container(
                              width: 60,
                              height: 14,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            } else if (state is CategoryPageError) {
              return Center(child: Text(state.error));
            } else {
              return const Center(child: Text('No todos found'));
            }
          },
        ),
      ),
      // ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(
            context,
            AppRoutes.addEditToDo,
            arguments: {'categories': categories, 'token': widget.token},
          );
          if (!context.mounted) return;

          // Check if result indicates data was saved, then refresh
          if (result == true) {
            context.read<CategoryPageBloc>().add(
              FetchTodos(widget.userId, widget.token),
            ); // or however you fetch your data
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData getIconForCategory(String name) {
    switch (name.toLowerCase()) {
      case 'all':
        return Icons.content_paste;
      case 'personal':
        return Icons.person;
      case 'work':
        return Icons.business;
      case 'shopping':
        return Icons.shopping_cart;
      case 'study':
        return Icons.border_color_outlined;
      case 'home':
        return Icons.home;
      case 'fitness':
        return Icons.fitness_center;
      case 'learning':
        return Icons.menu_book;
      case 'travel':
        return Icons.airplane_ticket_sharp;
      default:
        return Icons.category;
    }
  }
}
