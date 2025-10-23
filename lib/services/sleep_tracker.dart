import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SleepTrackerPage extends StatefulWidget {
  const SleepTrackerPage({super.key});

  @override
  State<StatefulWidget> createState() => _SleepTrackerPageState();
}

class _SleepTrackerPageState extends State<SleepTrackerPage> {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _movement = 0.0;
  DateTime? _sleepStart;
  bool _isSleeping = false;
  List<Map<String, dynamic>> _sleepSessions = [];

  @override
  void initState() {
    super.initState();
    _loadSleepSessions();

    // Listen to accelerometer
    _accelSub = accelerometerEventStream().listen((AccelerometerEvent event) {
      // double motion = event.x.abs() + event.y.abs() + event.z.abs();
      // Accelerometer measures gravity + motion.
      double motion = sqrt(event.x * event.x + event.y * event.y + event.z * event.z) - 9.8;

      setState(() {
        _movement = motion;
      });

      // Threshold for “low movement” → consider sleeping
      if (motion < 0.5) {
        if (!_isSleeping) {
          _sleepStart = DateTime.now();
          _isSleeping = true;
        }
      } else {
        if (_isSleeping) {
          Duration slept = DateTime.now().difference(_sleepStart!);
          if (slept.inMinutes >= 30) {
            final session = {
              'start': _sleepStart!.toIso8601String(),
              'end': DateTime.now().toIso8601String(),
              'duration': slept.inMinutes
            };
            _sleepSessions.add(session);
            _saveSleepSessions();
          }
          _isSleeping = false;
        }
      }
    });
  }

  Future<void> _loadSleepSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('sleep_sessions');
    if (data != null) {
      final List decoded = jsonDecode(data);
      setState(() {
        _sleepSessions = decoded
            .map((e) => {
          'start': DateTime.parse(e['start']),
          'end': DateTime.parse(e['end']),
          'duration': e['duration']
        })
            .toList();
      });
    }
  }

  Future<void> _saveSleepSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_sleepSessions
        .map((e) => {
      'start': (e['start'] as DateTime).toIso8601String(),
      'end': (e['end'] as DateTime).toIso8601String(),
      'duration': e['duration']
    })
        .toList());
    await prefs.setString('sleep_sessions', data);
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    super.dispose();
  }

  String formatDuration(int minutes) {
    int h = minutes ~/ 60;
    int m = minutes % 60;
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sleep Tracker"), backgroundColor: Colors.purple[200],),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              _isSleeping ? "User is sleeping..." : "User is awake",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _isSleeping ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text("Current Motion: ${_movement.toStringAsFixed(2)}"),
            const Divider(height: 40),
            const Text("Sleep Sessions Today:", style: TextStyle(fontSize: 18)),
            Expanded(
              child: ListView.builder(
                itemCount: _sleepSessions.length,
                itemBuilder: (context, index) {
                  final session = _sleepSessions[index];
                  return ListTile(
                    title: Text(
                        "${(session['start'] as DateTime).hour}:${(session['start'] as DateTime).minute} - ${(session['end'] as DateTime).hour}:${(session['end'] as DateTime).minute}"),
                    subtitle:
                    Text("Duration: ${formatDuration(session['duration'])}"),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'dart:async';
// import 'dart:developer';
// import 'dart:math' hide log;
// import 'package:flutter/material.dart';
// import 'package:sensors_plus/sensors_plus.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_sound/flutter_sound.dart';
//
// class SleepTrackerPage extends StatefulWidget {
//   const SleepTrackerPage({super.key});
//
//   @override
//   _SleepTrackerPageState createState() => _SleepTrackerPageState();
// }
//
// class _SleepTrackerPageState extends State<SleepTrackerPage> {
//   StreamSubscription<AccelerometerEvent>? _accelSub;
//   StreamSubscription<GyroscopeEvent>? _gyroSub;
//
//   double _motionScore = 0.0;
//   double _rotationScore = 0.0;
//   DateTime? _sleepStart;
//   bool _isSleeping = false;
//   List<Map<String, dynamic>> _sleepSessions = [];
//
//   // Smart alarm
//   DateTime? _targetWakeUp;
//   bool _alarmTriggered = false;
//
//   // Optional: microphone recording (flutter_sound)
//   final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
//   bool _isRecorderInitialized = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadSleepSessions();
//     _startSensors();
//     _initRecorder();
//   }
//
//   Future<void> _loadSleepSessions() async {
//     final prefs = await SharedPreferences.getInstance();
//     final data = prefs.getStringList("sleep_sessions") ?? [];
//     setState(() {
//       _sleepSessions = data.map((e) => Map<String, dynamic>.from(Uri.splitQueryString(e))).toList();
//     });
//   }
//
//   Future<void> _saveSleepSessions() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setStringList("sleep_sessions",
//         _sleepSessions.map((e) => Uri(queryParameters: e.map((k, v) => MapEntry(k, v.toString()))).query).toList());
//   }
//
//   void _startSensors() {
//     _accelSub = accelerometerEventStream().listen((event) => _processSensors(event: event));
//     _gyroSub = gyroscopeEventStream().listen((event) => _processSensors(gyroEvent: event));
//   }
//
//   void _processSensors({AccelerometerEvent? event, GyroscopeEvent? gyroEvent}) {
//     if (event != null) {
//       _motionScore = sqrt(event.x * event.x + event.y * event.y + event.z * event.z) - 9.8;
//     }
//     if (gyroEvent != null) {
//       _rotationScore = sqrt(gyroEvent.x * gyroEvent.x +
//           gyroEvent.y * gyroEvent.y +
//           gyroEvent.z * gyroEvent.z);
//     }
//
//     // Combined sleep metric
//     double activityScore = _motionScore + _rotationScore;
//
//     if (activityScore < 0.5) {
//       if (!_isSleeping) {
//         _sleepStart = DateTime.now();
//         _isSleeping = true;
//       }
//     } else {
//       if (_isSleeping) {
//         Duration slept = DateTime.now().difference(_sleepStart!);
//         // if (slept.inMinutes >= 30) {
//           _sleepSessions.add({
//             'start': _sleepStart!.toIso8601String(),
//             'end': DateTime.now().toIso8601String(),
//             'duration': slept.inMinutes.toString(),
//             'stage': _motionScore + _rotationScore < 0.2 ? "Deep" : "Light"
//           });
//           _saveSleepSessions();
//         // }
//         _isSleeping = false;
//       }
//     }
//
//     _checkSmartAlarm(activityScore);
//     setState(() {});
//   }
//
//   void _checkSmartAlarm(double activityScore) {
//     if (_targetWakeUp == null || _alarmTriggered) return;
//     DateTime now = DateTime.now();
//     if (now.isAfter(_targetWakeUp!.subtract(Duration(minutes: 30))) &&
//         now.isBefore(_targetWakeUp!)) {
//       // wake in light sleep
//       if (activityScore < 0.5) {
//         _triggerAlarm();
//       }
//     }
//   }
//
//   void _triggerAlarm() {
//     _alarmTriggered = true;
//     // You can integrate flutter_ringtone_player or local_notifications
//     log("Alarm! Time to wake up gently.");
//   }
//
//   Future<void> _initRecorder() async {
//     await _recorder.openRecorder();
//     _isRecorderInitialized = true;
//     // Optional: start recording ambient sound
//   }
//
//   @override
//   void dispose() {
//     _accelSub?.cancel();
//     _gyroSub?.cancel();
//     _recorder.closeRecorder();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Sleep Tracker"), backgroundColor: Colors.purple[200]),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(children: [
//           Text(_isSleeping ? "Sleeping..." : "Awake",
//               style: TextStyle(
//                   fontSize: 22, fontWeight: FontWeight.bold, color: _isSleeping ? Colors.green : Colors.red)),
//           Text("Motion: ${_motionScore.toStringAsFixed(2)}, Rotation: ${_rotationScore.toStringAsFixed(2)}"),
//           const Divider(height: 40),
//           const Text("Sleep Sessions Today:", style: TextStyle(fontSize: 18)),
//           Expanded(
//             child: ListView.builder(
//               itemCount: _sleepSessions.length,
//               itemBuilder: (context, index) {
//                 final session = _sleepSessions[index];
//                 DateTime start = DateTime.parse(session['start']);
//                 DateTime end = DateTime.parse(session['end']);
//                 return ListTile(
//                   title: Text("${start.hour}:${start.minute} - ${end.hour}:${end.minute}"),
//                   subtitle: Text("Duration: ${session['duration']} min, Stage: ${session['stage']}"),
//                 );
//               },
//             ),
//           ),
//         ]),
//       ),
//     );
//   }
// }
