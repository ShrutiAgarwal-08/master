part of 'permissions_page_bloc.dart';

@immutable
sealed class PermissionsPageState {}

final class PermissionsInitial extends PermissionsPageState {}
final class PermissionsGranted extends PermissionsPageState {
  final PermissionType permissionType;
  PermissionsGranted(this.permissionType);
}
final class PermissionsDenied extends PermissionsPageState {
  final PermissionType permissionType;
  PermissionsDenied(this.permissionType);
}
final class PermissionsDeniedPermanently extends PermissionsPageState {
  final PermissionType permissionType;
  PermissionsDeniedPermanently(this.permissionType);
}
