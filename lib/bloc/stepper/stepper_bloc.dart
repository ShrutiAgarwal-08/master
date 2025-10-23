
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'stepper_event.dart';
part 'stepper_state.dart';

// class StepperBloc extends Bloc<StepperEvent, StepperState> {
//   StepperBloc() : super(StepperState(activeStep: 0)) {
//     on<NextStep>((event, emit) {
//       emit(state.copyWith(activeStep: state.activeStep + 1));
//     });
//
//     on<PreviousStep>((event, emit) {
//       emit(state.copyWith(activeStep: state.activeStep - 1));
//     });
//
//     on<GoToStep>((event, emit) {
//       emit(state.copyWith(activeStep: event.stepIndex));
//     });
//   }
// }
class StepperBloc extends Bloc<StepperEvent, StepperState> {
  StepperBloc() : super(StepperState(activeStep: 0)) {
    on<NextStep>((event, emit) {
      emit(state.copyWith(activeStep: state.activeStep + 1));
    });

    on<PreviousStep>((event, emit) {
      emit(state.copyWith(activeStep: state.activeStep - 1));
    });
  // final int stepCount;
  //
  // StepperBloc({required this.stepCount}) : super(StepperState.initial()) {
  //   on<NextStep>((event, emit) {
  //     if (state.activeStep < stepCount - 1) {
  //       emit(state.copyWith(activeStep: state.activeStep + 1));
  //     }
  //   });
  //
  //   on<PreviousStep>((event, emit) {
  //     if (state.activeStep > 0) {
  //       emit(state.copyWith(activeStep: state.activeStep - 1));
  //     }
  //   });
  }
}

