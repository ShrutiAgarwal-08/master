import 'package:flutter/widgets.dart';

class AppLifecycleObserver with WidgetsBindingObserver {
  bool wasInBackground = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      wasInBackground = true;
    } else if (state == AppLifecycleState.resumed) {
      // app just came back from background
    }
  }
}
