import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'multi_form_event.dart';
part 'multi_form_state.dart';

class MultiFormBloc extends Bloc<MultiFormEvent, MultiFormState> {
  MultiFormBloc() : super(MultiFormState()) {
    on<UpdateGender>((event, emit) {
      emit(state.copyWith(gender: event.gender));
    });

    on<UpdateSelectedDays>((event, emit) {
      emit(state.copyWith(selectedDays: event.selectedDays));
    });

    on<UpdateSelectedLanguages>((event, emit) {
      emit(state.copyWith(selectedLanguages: event.languages));
    });

    on<UpdateLivingStatus>((event, emit) {
      emit(state.copyWith(livingStatus: event.status));
    });

    on<UpdatePaymentIndex>((event, emit) {
      emit(state.copyWith(selectedPaymentIndex: event.index));
    });
  }
}
