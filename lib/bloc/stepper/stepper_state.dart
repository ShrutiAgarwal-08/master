part of 'stepper_bloc.dart';

@immutable
// class StepperState {
//   final int activeStep;
//   const StepperState({required this.activeStep});
//
//   StepperState copyWith({int? activeStep}) {
//     return StepperState(activeStep: activeStep ?? this.activeStep);
//   }
// }
class StepperState {
  final int activeStep;

  const StepperState({required this.activeStep});

  StepperState copyWith({int? activeStep}) {
    return StepperState(
      activeStep: activeStep ?? this.activeStep,
    );
  }

  factory StepperState.initial() => StepperState(activeStep: 0);
}
