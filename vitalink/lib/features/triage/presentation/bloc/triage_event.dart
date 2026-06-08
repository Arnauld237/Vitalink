part of 'triage_bloc.dart';

abstract class TriageEvent extends Equatable {
  const TriageEvent();

  @override
  List<Object?> get props => [];
}

class TriageAnalyseRequested extends TriageEvent {
  final String symptomes;
  final Map<String, dynamic> profilPatient;

  const TriageAnalyseRequested({
    required this.symptomes,
    required this.profilPatient,
  });

  @override
  List<Object?> get props => [symptomes, profilPatient];
}

class TriageHistoryRequested extends TriageEvent {
  const TriageHistoryRequested();

  @override
  List<Object?> get props => [];
}
