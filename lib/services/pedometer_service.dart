import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PedometerPage extends StatefulWidget {
  const PedometerPage({super.key});

  @override
  State<StatefulWidget> createState() => _PedometerPageState();
}

class _PedometerPageState extends State<PedometerPage> {
  // String _steps = '0';
  // String _status = 'unknown';
  //
  // @override
  // void initState() {
  //   super.initState();
  //   initPlatformState();
  // }
  //
  // void initPlatformState() {
  //   // Step count stream
  //   Pedometer.stepCountStream.listen(
  //         (StepCount event) {
  //       setState(() => _steps = event.steps.toString());
  //     },
  //     onError: (error) {
  //       log('Step Count Error: $error');
  //     },
  //   );
  //
  //   // Pedestrian status stream (walking / stopped)
  //   Pedometer.pedestrianStatusStream.listen(
  //         (PedestrianStatus event) {
  //       setState(() => _status = event.status);
  //     },
  //     onError: (error) {
  //       log('Pedestrian Status Error: $error');
  //     },
  //   );
  // }
  late Stream<StepCount> _stepCountStream;
  late Stream<PedestrianStatus> _pedestrianStatusStream;
  String _status = 'Stopped';
  int _stepsToday = 0;
  int _baseline = -1;
  Map<String, int> _weeklySteps = {}; // For daily summary

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  void onStepCount(StepCount event) async {
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split("T").first;

    if (_baseline == -1 || prefs.getString("baseline_date") != today) {
      // New day → reset baseline
      _baseline = event.steps;
      prefs.setInt("baseline_steps", _baseline);
      prefs.setString("baseline_date", today);
      _stepsToday = 0;
    } else {
      _stepsToday = event.steps - _baseline;
    }

    setState(() {});

    // Save daily steps
    prefs.setInt("steps_$today", _stepsToday);

    // Update weekly summary
    _loadWeeklySteps();
  }

  void onPedestrianStatusChanged(PedestrianStatus event) {
    log('$event');
    setState(() {
      _status = event.status;
    });
  }

  void onPedestrianStatusError(error) {
    log('onPedestrianStatusError: $error');
    setState(() {
      _status = 'Pedestrian Status not available';
    });
    log(_status);
  }

  void onStepCountError(error) {
    log('onStepCountError: $error');
    setState(() {
      _stepsToday = 0;
    });
  }

  Future<bool> _checkActivityRecognitionPermission() async {
    bool granted = await Permission.activityRecognition.isGranted;

    if (!granted) {
      granted = await Permission.activityRecognition.request() ==
          PermissionStatus.granted;
    }

    return granted;
  }

  void initPlatformState() async {
    bool granted = await _checkActivityRecognitionPermission();
    if (!granted) return;

    // Load saved baseline and steps for today
    final prefs = await SharedPreferences.getInstance();
    String today = DateTime.now().toIso8601String().split("T").first;

    _baseline = prefs.getInt("baseline_steps") ?? -1;
    _stepsToday = prefs.getInt("steps_$today") ?? 0;
    setState(() {});
    // Listen to step count stream
    _stepCountStream = Pedometer.stepCountStream;
    _stepCountStream.listen(onStepCount).onError(onStepCountError);

    // Listen to pedestrian status
    _pedestrianStatusStream = Pedometer.pedestrianStatusStream;
    _pedestrianStatusStream.listen(onPedestrianStatusChanged).onError(onPedestrianStatusError);

    // Load weekly summary
    _loadWeeklySteps();

    setState(() {});
  }

  Future<void> _loadWeeklySteps() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, int> temp = {};

    for (int i = 0; i < 7; i++) {
      String date = DateTime.now().subtract(Duration(days: i)).toIso8601String().split("T").first;
      int steps = prefs.getInt("steps_$date") ?? 0;
      temp[date] = steps;
    }

    setState(() {
      _weeklySteps = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Pedometer"), backgroundColor: Colors.purple[200]),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Steps Taken:", style: TextStyle(fontSize: 30)),
              Text("$_stepsToday", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              SizedBox(height: 20),
              Text(
                'Pedestrian Status:',
                style: TextStyle(fontSize: 30),
              ),
              Icon(
                _status == 'walking'
                    ? Icons.directions_walk
                    : _status == 'stopped'
                    ? Icons.accessibility_new
                    : Icons.error,
                size: 100,
              ),
              Center(
                child: Text(
                  _status,
                  style: _status == 'walking' || _status == 'stopped'
                      ? TextStyle(fontSize: 30)
                      : TextStyle(fontSize: 20, color: Colors.red),
                ),
              ),
              SizedBox(height: 40),
              Text("Last 7 Days Steps Summary", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: _weeklySteps.length,
                itemBuilder: (context, index) {
                  String date = _weeklySteps.keys.elementAt(index);
                  int steps = _weeklySteps[date] ?? 0;
                  return ListTile(
                    title: Text(date),
                    trailing: Text(steps.toString()),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
