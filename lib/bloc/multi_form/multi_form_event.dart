part of 'multi_form_bloc.dart';

@immutable
sealed class MultiFormEvent {}

class UpdateGender extends MultiFormEvent {
  final String gender;
  UpdateGender(this.gender);
}

class UpdateLivingStatus extends MultiFormEvent {
  final String status;
  UpdateLivingStatus(this.status);
}

class UpdateSelectedDays extends MultiFormEvent {
  final List<String> selectedDays;
  UpdateSelectedDays(this.selectedDays);
}

class UpdateSelectedLanguages extends MultiFormEvent {
  final List<String> languages;
  UpdateSelectedLanguages(this.languages);
}

class UpdatePaymentIndex extends MultiFormEvent {
  final int index;
  UpdatePaymentIndex(this.index);
}
