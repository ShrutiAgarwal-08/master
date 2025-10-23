part of 'multi_form_bloc.dart';

@immutable
class MultiFormState {
  final String gender;
  final List<String> selectedDays;
  final List<String> selectedLanguages;
  final String livingStatus;
  final int selectedPaymentIndex;

  const MultiFormState({
    this.gender = 'Male',
    this.selectedDays = const [],
    this.selectedLanguages = const [],
    this.livingStatus = '',
    this.selectedPaymentIndex = 0,
  });

  MultiFormState copyWith({
    String? gender,
    List<String>? selectedDays,
    List<String>? selectedLanguages,
    String? livingStatus,
    int? selectedPaymentIndex,
  }) {
    return MultiFormState(
      gender: gender ?? this.gender,
      selectedDays: selectedDays ?? this.selectedDays,
      selectedLanguages: selectedLanguages ?? this.selectedLanguages,
      livingStatus: livingStatus ?? this.livingStatus,
      selectedPaymentIndex: selectedPaymentIndex ?? this.selectedPaymentIndex,
    );
  }
}

// final class MultiFormInitial extends MultiFormState {}
