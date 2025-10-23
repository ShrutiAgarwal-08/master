part of 'permissions_page_bloc.dart';
//
@immutable
sealed class PermissionsPageEvent {}
//
// class RequestLocationPermission extends PermissionsPageEvent {}
// class RequestReadPermission extends PermissionsPageEvent {}
// class RequestWritePermission extends PermissionsPageEvent {}
// class RequestCameraPermission extends PermissionsPageEvent {}
// class RequestMicrophonePermission extends PermissionsPageEvent {}

enum PermissionType { none, camera, location, storage, microphone, notification}
class RequestPermission extends PermissionsPageEvent {
  final PermissionType permissionType;

  RequestPermission(this.permissionType);
}

