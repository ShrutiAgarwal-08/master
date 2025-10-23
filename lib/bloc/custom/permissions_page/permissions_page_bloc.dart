import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

part 'permissions_page_event.dart';
part 'permissions_page_state.dart';

// class PermissionsPageBloc
//     extends Bloc<PermissionsPageEvent, PermissionsPageState> {
//   PermissionsPageBloc() : super(PermissionsInitial()) {
//     on<RequestLocationPermission>(
//       (event, emit) => _handlePermissionRequest(Permission.location, emit),
//     );
//     on<RequestReadPermission>(
//       (event, emit) => _handlePermissionRequest(Permission.storage, emit),
//     );
//     on<RequestWritePermission>(
//       (event, emit) =>
//           _handlePermissionRequest(Permission.manageExternalStorage, emit),
//     );
//     on<RequestCameraPermission>(
//       (event, emit) => _handlePermissionRequest(Permission.camera, emit),
//     );
//     on<RequestMicrophonePermission>(
//       (event, emit) => _handlePermissionRequest(Permission.microphone, emit),
//     );
//   }
//
//   Future<void> _handlePermissionRequest(
//     Permission permission,
//     Emitter<PermissionsPageState> emit,
//   ) async {
//     final status = await permission.status;
//     if (status.isGranted) {
//       emit(PermissionsGranted());
//     } else {
//       final newStatus = await permission.request();
//       if (newStatus.isGranted) {
//         emit(PermissionsGranted());
//       } else if (newStatus.isPermanentlyDenied) {
//         emit(PermissionsDeniedPermanently());
//       } else {
//         emit(PermissionsDenied());
//       }
//     }
//   }
// }

Permission _mapPermissionTypeToPermission(PermissionType type) {
  switch (type) {
    case PermissionType.camera:
      return Permission.camera;
    case PermissionType.location:
      return Permission.location;
    case PermissionType.storage:
      return Permission.storage;
    case PermissionType.microphone:
      return Permission.microphone;
    case PermissionType.notification:
      return Permission.notification;
    default:
      return Permission.storage;
  }
}

class PermissionsPageBloc
    extends Bloc<PermissionsPageEvent, PermissionsPageState> {
  PermissionsPageBloc() : super(PermissionsInitial()) {
    on<RequestPermission>((event, emit) {
      final permission = _mapPermissionTypeToPermission(event.permissionType);
      return _handlePermissionRequest(permission, emit, event.permissionType);
    });
  }

  Future<void> _handlePermissionRequest(
    Permission permission,
    Emitter<PermissionsPageState> emit,
      PermissionType permissionType
  ) async {
    final status = await permission.status;
    if (status.isGranted) {
      emit(PermissionsGranted(permissionType));
    } else {
      final newStatus = await permission.request();
      if (newStatus.isGranted) {
        emit(PermissionsGranted(permissionType));
      } else if (newStatus.isPermanentlyDenied) {
        emit(PermissionsDeniedPermanently(permissionType));
      } else {
        emit(PermissionsDenied(permissionType));
      }
    }
  }
}
