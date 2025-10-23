part of 'stepper_bloc.dart';

@immutable
sealed class StepperEvent {}
//
// class NextStep extends StepperEvent {}
//
// class PreviousStep extends StepperEvent {}
//
// class GoToStep extends StepperEvent {
//   final int stepIndex;
//   GoToStep(this.stepIndex);
// }
// abstract class StepperEvent {}

class NextStep extends StepperEvent {}

class PreviousStep extends StepperEvent {}
