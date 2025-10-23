// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:usage_stats/usage_stats.dart';
//
// class UsageExample extends StatefulWidget {
//   const UsageExample({super.key});
//
//   @override
//   _UsageExampleState createState() => _UsageExampleState();
// }
//
// class _UsageExampleState extends State<UsageExample> {
//   List<UsageInfo> _usageStats = [];
//
//   Future<void> _getUsageStats() async {
//     try {
//       DateTime endDate = DateTime.now();
//       DateTime startDate = endDate.subtract(Duration(days: 1));
//
//       // Check permission
//       bool? granted = await UsageStats.checkUsagePermission();
//       if (granted != true) {
//         await UsageStats.grantUsagePermission(); // Opens settings
//       }
//
//       // Fetch stats
//       List<UsageInfo> stats = await UsageStats.queryUsageStats(
//         startDate,
//         endDate,
//       );
//
//       setState(() {
//         _usageStats = stats;
//       });
//     } catch (e) {
//       log("Error: $e");
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _getUsageStats();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("App Usage Stats")),
//       body: ListView.builder(
//         itemCount: _usageStats.length,
//         itemBuilder: (context, index) {
//           final stat = _usageStats[index];
//           return ListTile(
//             title: Text(stat.packageName ?? "Unknown"),
//             subtitle: Text(
//               "Foreground time: ${(int.parse(stat.totalTimeInForeground ?? '0') / 1000).toStringAsFixed(0)} sec",
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:installed_apps/app_info.dart';
// import 'package:usage_stats/usage_stats.dart';
// import 'package:installed_apps/installed_apps.dart';
//
// class PhoneUsageAccess extends StatefulWidget {
//   const PhoneUsageAccess({super.key});
//
//   @override
//   _PhoneUsageAccessState createState() => _PhoneUsageAccessState();
// }
//
// class _PhoneUsageAccessState extends State<PhoneUsageAccess> {
//   List<UsageInfo> _usageStats = [];
//   Map<String, Map<String, dynamic>> _appInfoMap = {};
//
//   Future<void> _getUsageStats() async {
//     try {
//       DateTime endDate = DateTime.now();
//       DateTime startDate = endDate.subtract(const Duration(days: 1));
//
//       // Check permission
//       bool? granted = await UsageStats.checkUsagePermission();
//       if (granted != true) {
//         await UsageStats.grantUsagePermission();
//       }
//
//       // Fetch usage stats
//       List<UsageInfo> stats = await UsageStats.queryUsageStats(startDate, endDate);
//
//       // Aggregate total foreground time per package
//       Map<String, int> totalTimeMap = {};
//       for (var stat in stats) {
//         final pkg = stat.packageName ?? '';
//         final time = int.tryParse(stat.totalTimeInForeground ?? '0') ?? 0;
//         totalTimeMap[pkg] = (totalTimeMap[pkg] ?? 0) + time;
//       }
//
//       // Fetch installed apps
//       List<AppInfo> apps = await InstalledApps.getInstalledApps();
//
//       // Map package names to app names
//       Map<String, Map<String, dynamic>> appMap = {};
//       for (var app in apps) {
//         var appInfo = await InstalledApps.getAppInfo(app.packageName, BuiltWith.flutter);
//         appMap[app.packageName] = {
//           'name': appInfo!.name,
//           'icon': appInfo.icon,
//         };
//       }
//
//       // Convert aggregated data to a list for display
//       List<Map<String, dynamic>> aggregatedUsage = totalTimeMap.entries.map((e) {
//         final app = appMap[e.key];
//         return {
//           'packageName': e.key,
//           'appName': app?['name'] ?? e.key,
//           'icon': app?['icon'],
//           'totalTime': e.value,
//         };
//       }).toList();
//
//       setState(() {
//         // Replace _usageStats with aggregated list
//         _usageStats = aggregatedUsage
//             .map((e) => UsageInfo(
//           packageName: e['packageName'],
//           totalTimeInForeground: e['totalTime'].toString(),
//         ))
//             .toList();
//         _appInfoMap = appMap;
//       });
//     } catch (e) {
//       log("Error: $e");
//     }
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _getUsageStats();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("App Usage Stats")),
//       body: ListView.builder(
//         itemCount: _usageStats.length,
//         itemBuilder: (context, index) {
//           final stat = _usageStats[index];
//           final pkg = stat.packageName ?? '';
//           final app = _appInfoMap[pkg];
//           final appName = app?['name'] ?? pkg;
//           final iconWidget = app?['icon'] != null
//               ? Image.memory(app!['icon']!, width: 40, height: 40)
//               : null;
//
//           return ListTile(
//             leading: iconWidget,
//             title: Text(appName),
//             subtitle: Text(
//               "Foreground time: ${(int.parse(stat.totalTimeInForeground ?? '0') / 1000).toStringAsFixed(0)} sec",
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
// import 'dart:developer';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:installed_apps/installed_apps.dart';
// import 'package:installed_apps/app_info.dart';
// import 'package:usage_stats/usage_stats.dart';
//
// class PhoneUsageAccess extends StatefulWidget {
//   const PhoneUsageAccess({super.key});
//
//   @override
//   _PhoneUsageAccessState createState() => _PhoneUsageAccessState();
// }
//
// class _PhoneUsageAccessState extends State<PhoneUsageAccess> {
//   List<Map<String, dynamic>> _appsUsage = [];
//   int _totalUsage = 0;
//
//   Future<void> _getUsageStats() async {
//     try {
//       DateTime endDate = DateTime.now();
//       DateTime startDate = endDate.subtract(const Duration(days: 1));
//
//       // Check permission
//       bool? granted = await UsageStats.checkUsagePermission();
//       if (granted != true) {
//         await UsageStats.grantUsagePermission();
//       }
//
//       // Fetch usage stats
//       List<UsageInfo> stats = await UsageStats.queryUsageStats(startDate, endDate);
//
//       // Aggregate total foreground time per package
//       Map<String, int> totalTimeMap = {};
//       for (var stat in stats) {
//         final pkg = stat.packageName ?? '';
//         final time = int.tryParse(stat.totalTimeInForeground ?? '0') ?? 0;
//         totalTimeMap[pkg] = (totalTimeMap[pkg] ?? 0) + time;
//       }
//
//       _totalUsage = totalTimeMap.values.fold(0, (a, b) => a + b);
//
//       // Fetch installed apps
//       List<AppInfo> apps = await InstalledApps.getInstalledApps();
//
//       // Map package names to app info
//       Map<String, Map<String, dynamic>> appMap = {};
//       for (var app in apps) {
//         var appInfo = await InstalledApps.getAppInfo(app.packageName, BuiltWith.flutter);
//         appMap[app.packageName] = {
//           'name': appInfo?.name ?? app.packageName,
//           'icon': appInfo?.icon,
//         };
//       }
//
//       // Combine usage with app info
//       List<Map<String, dynamic>> usageList = [];
//       totalTimeMap.forEach((pkg, time) {
//         usageList.add({
//           'package': pkg,
//           'name': appMap[pkg]?['name'] ?? pkg,
//           'icon': appMap[pkg]?['icon'] as Uint8List?,
//           'time': time,
//         });
//       });
//
//       // Sort by most used
//       usageList.sort((a, b) => b['time'].compareTo(a['time']));
//
//       setState(() {
//         _appsUsage = usageList;
//       });
//     } catch (e) {
//       log("Error: $e");
//     }
//   }
//
//   String formatTime(int milliseconds) {
//     int totalSeconds = (milliseconds / 1000).round();
//     int hours = totalSeconds ~/ 3600;
//     int minutes = (totalSeconds % 3600) ~/ 60;
//     return '${hours}h ${minutes}m';
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _getUsageStats();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Digital Wellbeing")),
//       body: Column(
//         children: [
//           // Total phone usage
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Text(
//               'Total screen time: ${formatTime(_totalUsage)}',
//               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//           ),
//           const Divider(),
//           // App usage list
//           Expanded(
//             child: ListView.builder(
//               itemCount: _appsUsage.length,
//               itemBuilder: (context, index) {
//                 final app = _appsUsage[index];
//                 final iconWidget = app['icon'] != null
//                     ? Image.memory(app['icon'], width: 40, height: 40)
//                     : const Icon(Icons.apps, size: 40);
//                 final usageTime = formatTime(app['time']);
//
//                 return ListTile(
//                   leading: iconWidget,
//                   title: Text(app['name']),
//                   subtitle: Text('Used: $usageTime'),
//                   trailing: SizedBox(
//                     width: 100,
//                     child: LinearProgressIndicator(
//                       value: _totalUsage == 0 ? 0 : app['time'] / _totalUsage,
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:typed_data';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:device_apps/device_apps.dart';
import 'package:usage_stats/usage_stats.dart';

class PhoneUsageAccess extends StatefulWidget {
  const PhoneUsageAccess({super.key});

  @override
  State<StatefulWidget> createState() => _PhoneUsageAccessState();
}

class _PhoneUsageAccessState extends State<PhoneUsageAccess> {
  List<Map<String, dynamic>> _appsUsage = [];
  int _totalUsage = 0;

  Future<void> _getUsageStats() async {
    try {
      DateTime endDate = DateTime.now();
      DateTime startDate = endDate.subtract(const Duration(days: 1));

      // Check permission
      bool? granted = await UsageStats.checkUsagePermission();
      if (granted != true) {
        await UsageStats.grantUsagePermission();
      }

      // Fetch usage stats
      List<UsageInfo> stats = await UsageStats.queryUsageStats(startDate, endDate);

      // Aggregate total foreground time per package
      Map<String, int> totalTimeMap = {};
      for (var stat in stats) {
        final pkg = stat.packageName ?? '';
        final time = int.tryParse(stat.totalTimeInForeground ?? '0') ?? 0;
        totalTimeMap[pkg] = (totalTimeMap[pkg] ?? 0) + time;
      }

      _totalUsage = totalTimeMap.values.fold(0, (a, b) => a + b);

      // Fetch all installed apps (system + user) with icons
      List<Application> apps = await DeviceApps.getInstalledApplications(
        includeSystemApps: true,
        includeAppIcons: true,
      );

      // Map package names to app info
      Map<String, Map<String, dynamic>> appMap = {};
      for (var app in apps) {
        appMap[app.packageName] = {
          'name': app.appName,
          'icon': app is ApplicationWithIcon ? app.icon : null,
        };
      }

      // Combine usage with app info
      List<Map<String, dynamic>> usageList = [];
      totalTimeMap.forEach((pkg, time) {
        usageList.add({
          'package': pkg,
          'name': appMap[pkg]?['name'] ?? pkg,
          'icon': appMap[pkg]?['icon'] as Uint8List?,
          'time': time,
        });
      });

      // Sort by most used
      usageList.sort((a, b) => b['time'].compareTo(a['time']));

      setState(() {
        _appsUsage = usageList;
      });
    } catch (e) {
      log("Error: $e");
    }
  }

  String formatTime(int milliseconds) {
    int totalSeconds = (milliseconds / 1000).round();
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    return '${hours}h ${minutes}m';
  }

  @override
  void initState() {
    super.initState();
    _getUsageStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Digital Wellbeing"), backgroundColor: Colors.purple[200],),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Total screen time: ${formatTime(_totalUsage)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: _appsUsage.length,
              itemBuilder: (context, index) {
                final app = _appsUsage[index];
                final iconWidget = app['icon'] != null
                    ? Image.memory(app['icon'], width: 40, height: 40)
                    : const Icon(Icons.apps, size: 40);
                final usageTime = formatTime(app['time']);

                return ListTile(
                  leading: iconWidget,
                  title: Text(app['name']),
                  subtitle: Text('Used: $usageTime'),
                  trailing: SizedBox(
                    width: 100,
                    child: LinearProgressIndicator(
                      value: _totalUsage == 0 ? 0 : app['time'] / _totalUsage,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

