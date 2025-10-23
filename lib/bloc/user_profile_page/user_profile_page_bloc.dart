// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// part 'user_profile_page_state.dart';
// part 'user_profile_page_event.dart';
//
// class UserProfilePageBloc
//     extends Bloc<UserProfilePageEvent, UserProfilePageState> {
//   String? selectedGender;
//   String? livingStatus;
//   List<String> availability = [];
//   List<String> languages = [];
//
//   UserProfilePageBloc() : super(UserProfilePageInitial()) {
//     on<UpdateGenderEvent>((event, emit) {
//       selectedGender = event.gender;
//       emit(UserProfilePageInitial()); // just refresh UI
//     });
//
//     on<UpdateAvailabilityEvent>((event, emit) {
//       availability = event.availability;
//       emit(UserProfilePageInitial()); // just refresh UI
//     });
//
//     on<UpdateLanguageEvent>((event, emit) {
//       languages = event.languages;
//       emit(UserProfilePageInitial()); // just refresh UI
//     });
//
//     on<UpdateLivingStatusEvent>((event, emit) {
//       livingStatus = event.livingStatus;
//       emit(UserProfilePageInitial()); // just refresh UI
//     });
//
//     on<ValidateProfileEvent>((event, emit) {
//       String? usernameError;
//       String? mobileError;
//       String? addressError;
//       String? genderError;
//       String? livingStatusError;
//
//       // username check
//       if (event.username.trim().isEmpty) {
//         usernameError = "Username cannot be empty";
//         // emit(UserProfilePageError("Username cannot be empty"));
//         // return;
//       }
//
//       // gender check
//       if (event.gender == null) {
//         genderError = "Please select gender";
//         // emit(UserProfilePageError("Please select gender"));
//         // return;
//       }
//
//       // mobile check (10 digits)
//       if (event.mobile.length != 10 ||
//           !RegExp(r'^[0-9]+$').hasMatch(event.mobile)) {
//         mobileError = "Enter valid 10-digit mobile number";
//         // emit(UserProfilePageError("Enter valid 10-digit mobile number"));
//         // return;
//       }
//
//       // address check
//       if (event.address.trim().isEmpty) {
//         addressError = "Address cannot be empty";
//         // emit(UserProfilePageError("Address cannot be empty"));
//         // return;
//       }
//
//       // living status check
//       if (event.livingStatus == null) {
//         livingStatusError = "Please select Living Status";
//         // emit(UserProfilePageError("Please select Living Status"));
//         // return;
//       }
//
//       // emit(UserProfilePageValid());
//       final validationState = UserProfilePageValidation(
//         usernameError: usernameError,
//         mobileError: mobileError,
//         addressError: addressError,
//         genderError: genderError,
//         livingStatusError: livingStatusError,
//       );
//
//       if (validationState.isValid) {
//         emit(UserProfilePageValid());
//       } else {
//         emit(validationState);
//       }
//     });
//
//     // on<ValidatePreferencesEvent>((event, emit) {
//     //   // username check
//     //   if (event.availability == null || event.availability!.isEmpty) {
//     //     emit(UserProfilePageError("Please select availability"));
//     //     return;
//     //   }
//     //
//     //   // gender check
//     //   if (event.languages == null || event.languages!.isEmpty) {
//     //     emit(UserProfilePageError("Please select languages"));
//     //     return;
//     //   }
//     //
//     //   // mobile check (10 digits)
//     //   if (event.fromTime.isEmpty) {
//     //     emit(UserProfilePageError("Enter from time"));
//     //     return;
//     //   }
//     //
//     //   // address check
//     //   if (event.toTime.isEmpty) {
//     //     emit(UserProfilePageError("Enter to time"));
//     //     return;
//     //   }
//     //
//     //   emit(UserProfilePageValid());
//     // });
//   }
// }
import 'dart:async';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:todo_bloc_app/repo/medicine_repo.dart';
import 'user_profile_page_event.dart';
import 'user_profile_page_state.dart';

class UserProfilePageBloc extends HydratedBloc<UserProfilePageEvent, UserProfilePageState> {
  UserProfilePageBloc() : super(const UserProfilePageState()) {
    on<FullNameChanged>(_onFullNameChanged);
    on<MobileChanged>(_onMobileChanged);
    on<AddressChanged>(_onAddressChanged);
    on<GenderChanged>(_onGenderChanged);
    on<LivingStatusChanged>(_onLivingStatusChanged);
    on<MedicineNameChanged>(_onMedicineChanged);
    on<ValidateStep1>(_onValidateStep1);
    on<ResetValidation>(_onResetValidation);
  }

  @override
  UserProfilePageState? fromJson(Map<String, dynamic> json) {
    try {
      return UserProfilePageState(
        fullName: json['fullName'] ?? '',
        mobile: json['mobile'] ?? '',
        address: json['address'] ?? '',
        gender: json['gender'] ?? '',
        livingStatus: json['livingStatus'] ?? '',
        medicine: json['medicine'] ?? '',
        isStepValid: json['isStepValid'] ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(UserProfilePageState state) {
    return {
      'fullName': state.fullName,
      'mobile': state.mobile,
      'address': state.address,
      'gender': state.gender,
      'livingStatus': state.livingStatus,
      'medicine': state.medicine,
      'isStepValid': state.isStepValid,
    };
  }
  void _onFullNameChanged(FullNameChanged event, Emitter<UserProfilePageState> emit) {
    final error = event.fullName.trim().isEmpty ? "Name cannot be empty" : null;

    final isStepValid = _validateStep(
      fullName: event.fullName,
      mobile: state.mobile,
      address: state.address,
      gender: state.gender,
      livingStatus: state.livingStatus,
      medicine: state.medicine,
    );

    emit(state.copyWith(fullName: event.fullName, fullNameError: error, isStepValid: isStepValid));
  }

  bool _validateStep({
    required String fullName,
    required String mobile,
    required String address,
    required String gender,
    required String livingStatus,
    required String medicine,
  }) {
    final mobileRegex = RegExp(r'^[0-9]{10}$');
    return fullName.isNotEmpty &&
        mobileRegex.hasMatch(mobile) &&
        address.isNotEmpty &&
        gender.isNotEmpty &&
        medicine.isNotEmpty &&
        livingStatus.isNotEmpty;
  }

  // void _onFullNameChanged(FullNameChanged event, Emitter<UserProfilePageState> emit) {
  //   final error = event.fullName.trim().isEmpty ? "Name cannot be empty" : null;
  //   emit(state.copyWith(fullName: event.fullName, fullNameError: error));
  // }

  void _onMobileChanged(MobileChanged event, Emitter<UserProfilePageState> emit) {
    final regex = RegExp(r'^[0-9]{10}$');
    String? error;
    if (event.mobile.isEmpty) {
      error = "Mobile number is required";
    } else if (!regex.hasMatch(event.mobile)) {
      error = "Enter valid 10-digit number";
    }
    final isStepValid = _validateStep(
      fullName: state.fullName,
      mobile: event.mobile,
      address: state.address,
      gender: state.gender,
      livingStatus: state.livingStatus,
      medicine: state.medicine,
    );
    emit(state.copyWith(mobile: event.mobile, mobileError: error, isStepValid: isStepValid));
  }

  void _onAddressChanged(AddressChanged event, Emitter<UserProfilePageState> emit) {
    final error = event.address.trim().isEmpty ? "Address cannot be empty" : null;
    final isStepValid = _validateStep(
      fullName: state.fullName,
      mobile: state.mobile,
      address: event.address,
      gender: state.gender,
      livingStatus: state.livingStatus,
      medicine: state.medicine,
    );
    emit(state.copyWith(address: event.address, addressError: error, isStepValid: isStepValid));
  }

  void _onGenderChanged(GenderChanged event, Emitter<UserProfilePageState> emit) {
    final error = event.gender.isEmpty ? "Please select gender" : null;
    final isStepValid = _validateStep(
      fullName: state.fullName,
      mobile: state.mobile,
      address: state.address,
      gender: event.gender,
      livingStatus: state.livingStatus,
      medicine: state.medicine,
    );
    emit(state.copyWith(gender: event.gender, genderError: error, isStepValid: isStepValid));
  }

  void _onLivingStatusChanged(LivingStatusChanged event, Emitter<UserProfilePageState> emit) {
    final error = event.livingStatus.isEmpty ? "Please select living status" : null;
    final isStepValid = _validateStep(
      fullName: state.fullName,
      mobile: state.mobile,
      address: state.address,
      gender: state.gender,
      livingStatus: event.livingStatus,
      medicine: state.medicine,
    );
    emit(state.copyWith(livingStatus: event.livingStatus, livingStatusError: error, isStepValid: isStepValid));
  }

  void _onMedicineChanged(MedicineNameChanged event, Emitter<UserProfilePageState> emit) async{
    final fetchedMedicines = await MedRepo.fetchMedsInfo(event.medicine);

    final error = event.medicine.trim().isEmpty ? "Medicine name cannot be empty" : null;

    final isStepValid = _validateStep(
      fullName: state.fullName,
      mobile: state.mobile,
      address: state.address,
      gender: state.gender,
      livingStatus: state.livingStatus,
      medicine: event.medicine,
    );

    emit(state.copyWith(medicine: event.medicine, medicineError: error, isStepValid: isStepValid, medicineSuggestions: fetchedMedicines));
  }

  FutureOr<void> _onValidateStep1(ValidateStep1 event, Emitter<UserProfilePageState> emit) {
    final isStepValid = _validateStep(
      fullName: state.fullName,
      mobile: state.mobile,
      address: state.address,
      gender: state.gender,
      livingStatus: state.livingStatus,
      medicine: state.medicine,
    );

    emit(state.copyWith(isStepValid: isStepValid));
    // final fullNameError = state.fullName.trim().isEmpty ? "Name cannot be empty" : null;
    // final mobileRegex = RegExp(r'^[0-9]{10}$');
    // final mobileError = state.mobile.isEmpty
    //     ? "Mobile number is required"
    //     : (!mobileRegex.hasMatch(state.mobile) ? "Enter valid 10-digit number" : null);
    // final addressError = state.address.trim().isEmpty ? "Address cannot be empty" : null;
    // final genderError = state.gender.isEmpty ? "Please select gender" : null;
    // final livingStatusError = state.livingStatus.isEmpty ? "Please select living status" : null;
    //
    // final isStepValid = fullNameError == null &&
    //     mobileError == null &&
    //     addressError == null &&
    //     genderError == null &&
    //     livingStatusError == null;
    //
    // emit(state.copyWith(
    //   fullNameError: fullNameError,
    //   mobileError: mobileError,
    //   addressError: addressError,
    //   genderError: genderError,
    //   livingStatusError: livingStatusError,
    //   isStepValid: isStepValid,
    // ));
  }

  FutureOr<void> _onResetValidation(ResetValidation event, Emitter<UserProfilePageState> emit) {
    emit(state.copyWith(isStepValid: false));
  }

}

class SetPreferencesPageBloc extends HydratedBloc<SetPreferencesPageEvent, SetPreferencesPageState> {
  SetPreferencesPageBloc() : super(const SetPreferencesPageState()) {
    on<AvailabilityChanged>(_onAvailabilityChanged);
    on<FromTimeChanged>(_onFromTimeChanged);
    on<ToTimeChanged>(_onToTimeChanged);
    on<LanguagesChanged>(_onLanguagesChanged);
    on<ValidateStep2>(_onValidateStep2);
    on<ResetValidation2>(_onResetValidation);
  }

  @override
  SetPreferencesPageState? fromJson(Map<String, dynamic> json) {
    try {
      return SetPreferencesPageState(
        availability: List<String>.from(json['availability'] ?? []),
        fromTime: json['fromTime'] ?? '',
        toTime: json['toTime'] ?? '',
        languages: List<String>.from(json['languages'] ?? []),
        isStepValid: json['isStepValid'] ?? false,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Map<String, dynamic>? toJson(SetPreferencesPageState state) {
    return {
      'availability': state.availability,
      'fromTime': state.fromTime,
      'toTime': state.toTime,
      'languages': state.languages,
      'isStepValid': state.isStepValid,
    };
  }

  bool _validateStep({
    required List<String> availability,
    required String fromTime,
    required String toTime,
    required List<String> languages,
  }) {
    return availability.isNotEmpty && fromTime.isNotEmpty && toTime.isNotEmpty && languages.isNotEmpty;
  }

  void _onAvailabilityChanged(AvailabilityChanged event, Emitter<SetPreferencesPageState> emit) {
    final error = event.availability.isEmpty ? "Please select availability" : null;
    final isStepValid = _validateStep(
      availability: event.availability,
      fromTime: state.fromTime,
      toTime: state.toTime,
      languages: state.languages,
    );
    emit(state.copyWith(availability: event.availability, availabilityError: error, isStepValid: isStepValid));
  }

  void _onFromTimeChanged(FromTimeChanged event, Emitter<SetPreferencesPageState> emit) {
    final error = event.fromTime.trim().isEmpty ? "From Time cannot be empty" : null;
    final isStepValid = _validateStep(
      availability: state.availability,
      fromTime: event.fromTime,
      toTime: state.toTime,
      languages: state.languages,
    );
    emit(state.copyWith(fromTime: event.fromTime, fromTimeError: error, isStepValid: isStepValid));
  }

  void _onToTimeChanged(ToTimeChanged event, Emitter<SetPreferencesPageState> emit) {
    final error = event.toTime.trim().isEmpty ? "To Time cannot be empty" : null;
    final isStepValid = _validateStep(
      availability: state.availability,
      fromTime: state.fromTime,
      toTime: event.toTime,
      languages: state.languages,
    );
    emit(state.copyWith(toTime: event.toTime, toTimeError: error, isStepValid: isStepValid));
  }

  void _onLanguagesChanged(LanguagesChanged event, Emitter<SetPreferencesPageState> emit) {
    final error = event.languages.isEmpty ? "Please select languages" : null;
    final isStepValid = _validateStep(
      availability: state.availability,
      fromTime: state.fromTime,
      toTime: state.toTime,
      languages: event.languages,
    );
    emit(state.copyWith(languages: event.languages, languagesError: error, isStepValid: isStepValid));
  }

  FutureOr<void> _onValidateStep2(ValidateStep2 event, Emitter<SetPreferencesPageState> emit) {
    final isStepValid = _validateStep(
      availability: state.availability,
      fromTime: state.fromTime,
      toTime: state.toTime,
      languages: state.languages,
    );
    emit(state.copyWith(isStepValid: isStepValid));
    // final availabilityError = state.availability.isEmpty ? "Please select availability" : null;
    // final fromTimeError = state.fromTime.trim().isEmpty ? "Please select from time" : null;
    // final toTimeError = state.toTime.trim().isEmpty ? "Please select to time" : null;
    // final languagesError = state.languages.isEmpty ? "Please select languages" : null;
    //
    // final isStepValid = availabilityError == null &&
    //     fromTimeError == null &&
    //     toTimeError == null &&
    //     languagesError == null;
    //
    // emit(state.copyWith(
    //   availabilityError: availabilityError,
    //   fromTimeError: fromTimeError,
    //   toTimeError: toTimeError,
    //   languagesError: languagesError,
    //   isStepValid: isStepValid,
    // ));
  }

  FutureOr<void> _onResetValidation(ResetValidation2 event, Emitter<SetPreferencesPageState> emit) {
    emit(state.copyWith(isStepValid: false));
  }

}
