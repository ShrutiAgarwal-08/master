// part of 'user_profile_page_bloc.dart';
//
// @immutable
// abstract class UserProfilePageEvent {}
//
// class UpdateGenderEvent extends UserProfilePageEvent {
//   final String gender;
//   UpdateGenderEvent(this.gender);
// }
//
// class UpdateLivingStatusEvent extends UserProfilePageEvent {
//   final String livingStatus;
//   UpdateLivingStatusEvent(this.livingStatus);
// }
//
// class UpdateAvailabilityEvent extends UserProfilePageEvent {
//   final List<String> availability;
//   UpdateAvailabilityEvent(this.availability);
// }
//
// class UpdateLanguageEvent extends UserProfilePageEvent {
//   final List<String> languages;
//   UpdateLanguageEvent(this.languages);
// }
//
// class ValidateProfileEvent extends UserProfilePageEvent {
//   final String username;
//   final String mobile;
//   final String address;
//   final String? gender;
//   final String? livingStatus;
//
//   ValidateProfileEvent(this.username, this.mobile, this.address, this.gender, this.livingStatus,);
// }
//
// class ValidatePreferencesEvent extends UserProfilePageEvent {
//   final String fromTime;
//   final String toTime;
//   final List<String>? availability;
//   final List<String>? languages;
//
//   ValidatePreferencesEvent(this.fromTime, this.toTime, this.availability, this.languages);
// }
// user_profile_page_event.dart
import 'package:equatable/equatable.dart';

abstract class UserProfilePageEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

// Live update events
class FullNameChanged extends UserProfilePageEvent {
  final String fullName;
  FullNameChanged(this.fullName);

  @override
  List<Object?> get props => [fullName];
}

class MobileChanged extends UserProfilePageEvent {
  final String mobile;
  MobileChanged(this.mobile);

  @override
  List<Object?> get props => [mobile];
}

class AddressChanged extends UserProfilePageEvent {
  final String address;
  AddressChanged(this.address);

  @override
  List<Object?> get props => [address];
}

class GenderChanged extends UserProfilePageEvent {
  final String gender;
  GenderChanged(this.gender);

  @override
  List<Object?> get props => [gender];
}

class LivingStatusChanged extends UserProfilePageEvent {
  final String livingStatus;
  LivingStatusChanged(this.livingStatus);

  @override
  List<Object?> get props => [livingStatus];
}

class MedicineNameChanged extends UserProfilePageEvent {
  final String medicine;
  MedicineNameChanged(this.medicine);

  @override
  List<Object?> get props => [medicine];
}

abstract class SetPreferencesPageEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AvailabilityChanged extends SetPreferencesPageEvent {
  final List<String> availability;
  AvailabilityChanged(this.availability);

  @override
  List<Object?> get props => [availability];
}

class FromTimeChanged extends SetPreferencesPageEvent {
  final String fromTime;
  FromTimeChanged(this.fromTime);

  @override
  List<Object?> get props => [fromTime];
}

class ToTimeChanged extends SetPreferencesPageEvent {
  final String toTime;
  ToTimeChanged(this.toTime);

  @override
  List<Object?> get props => [toTime];
}

class LanguagesChanged extends SetPreferencesPageEvent {
  final List<String> languages;
  LanguagesChanged(this.languages);

  @override
  List<Object?> get props => [languages];
}

class ValidateStep1 extends UserProfilePageEvent {}

class ResetValidation extends UserProfilePageEvent {}

class ValidateStep2 extends SetPreferencesPageEvent {}

class ResetValidation2 extends SetPreferencesPageEvent {}

