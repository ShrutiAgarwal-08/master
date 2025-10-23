// part of 'user_profile_page_bloc.dart';
//
// @immutable
// abstract class UserProfilePageState {}
//
// final class UserProfilePageInitial extends UserProfilePageState {}
//
// final class UserProfilePageValid extends UserProfilePageState {}
//
// // final class UserProfilePageError extends UserProfilePageState {
// //   final String message;
// //   UserProfilePageError(this.message);
// // }
// final class UserProfilePageValidation extends UserProfilePageState {
//   final String? usernameError;
//   final String? mobileError;
//   final String? addressError;
//   final String? genderError;
//   final String? livingStatusError;
//
//   UserProfilePageValidation({
//     this.usernameError,
//     this.mobileError,
//     this.addressError,
//     this.genderError,
//     this.livingStatusError,
//   });
//
//   bool get isValid =>
//       usernameError == null &&
//           mobileError == null &&
//           addressError == null &&
//           genderError == null &&
//           livingStatusError == null;
// }
//
// final class UserProfilePageLoading extends UserProfilePageState {}
// user_profile_page_state.dart
import 'package:equatable/equatable.dart';

import '../../model/medicine.dart';

class UserProfilePageState extends Equatable {
  final String fullName;
  final String? fullNameError;

  final String mobile;
  final String? mobileError;

  final String address;
  final String? addressError;

  final String gender;
  final String? genderError;

  final String livingStatus;
  final String? livingStatusError;

  final String medicine;
  final String? medicineError;
  final List<Medicine> medicineSuggestions;

  final bool isStepValid;

  const UserProfilePageState({
    this.fullName = '',
    this.fullNameError,
    this.mobile = '',
    this.mobileError,
    this.address = '',
    this.addressError,
    this.gender = '',
    this.genderError,
    this.livingStatus = '',
    this.livingStatusError,
    this.medicine = '',
    this.medicineError,
    this.medicineSuggestions = const [],
    this.isStepValid = false,
  });

  UserProfilePageState copyWith({
    String? fullName,
    String? fullNameError,
    String? mobile,
    String? mobileError,
    String? address,
    String? addressError,
    String? gender,
    String? genderError,
    String? livingStatus,
    String? livingStatusError,
    String? medicine,
    String? medicineError,
    List<Medicine>? medicineSuggestions,
    bool? isStepValid,
  }) {
    return UserProfilePageState(
      fullName: fullName ?? this.fullName,
      fullNameError: fullNameError,
      mobile: mobile ?? this.mobile,
      mobileError: mobileError,
      address: address ?? this.address,
      addressError: addressError,
      gender: gender ?? this.gender,
      genderError: genderError,
      livingStatus: livingStatus ?? this.livingStatus,
      livingStatusError: livingStatusError,
      medicine: medicine ?? this.medicine,
      medicineError: medicineError,
      medicineSuggestions: medicineSuggestions ?? this.medicineSuggestions,
      isStepValid: isStepValid ?? this.isStepValid,
    );
  }

  @override
  List<Object?> get props => [
    fullName,
    fullNameError,
    mobile,
    mobileError,
    address,
    addressError,
    gender,
    genderError,
    livingStatus,
    livingStatusError,
    medicine,
    medicineError,
    medicineSuggestions,
    isStepValid,
  ];
}

class SetPreferencesPageState extends Equatable {
  final List<String> availability;
  final String? availabilityError;

  final String fromTime;
  final String? fromTimeError;

  final String toTime;
  final String? toTimeError;

  final List<String> languages;
  final String? languagesError;

  final bool isStepValid;

  const SetPreferencesPageState({
    this.availability = const [],
    this.availabilityError,
    this.fromTime = '',
    this.fromTimeError,
    this.toTime = '',
    this.toTimeError,
    this.languages = const [],
    this.languagesError,
    this.isStepValid = false,
  });

  SetPreferencesPageState copyWith({
    final List<String>? availability,
    final String? availabilityError,
    final String? fromTime,
    final String? fromTimeError,
    final String? toTime,
    final String? toTimeError,
    final List<String>? languages,
    final String? languagesError,
    bool? isStepValid,
  }) {
    return SetPreferencesPageState(
      availability: availability ?? this.availability,
      availabilityError: availabilityError,
      fromTime: fromTime ?? this.fromTime,
      fromTimeError: fromTimeError,
      toTime: toTime ?? this.toTime,
      toTimeError: toTimeError,
      languages: languages ?? this.languages,
      languagesError: languagesError,
      isStepValid: isStepValid ?? this.isStepValid,
    );
  }

  @override
  List<Object?> get props => [
    availability,
    availabilityError,
    fromTime,
    fromTimeError,
    toTime,
    toTimeError,
    languages,
    languagesError,
    isStepValid,
  ];
}
