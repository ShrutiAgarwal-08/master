import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import '../repo/todo_page_repo.dart';

class ConnectivityChecker extends InheritedWidget{
  ConnectivityChecker({super.key, required super.child}){
    final singletonConnectivity = Connectivity();
    singletonConnectivity.onConnectivityChanged.listen((status) {
      final hasConnection = status.any(
            (result) => result != ConnectivityResult.none,
      );
      log("Connection: $hasConnection, Time: ${DateTime.now()}");
      if (hasConnection) {
        syncPendingActions();
      }
    });
  }

  Future<void> syncPendingActions() async {
    log('Entered this function');
    final prefs = await SharedPreferences.getInstance();

    final pending = List<String>.from(
      prefs.getStringList('pending_updates') ?? [],
    );
    final token = prefs.getString('token')?? 'none';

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
        final response = await TodoPageRepo.updateTodo(id, token);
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
  bool updateShouldNotify(InheritedWidget oldWidget) {
    return true;
  }
}