part of 'triage_bloc.dart';

abstract class TriageState extends Equatable {
  const TriageState();

  @override
  List<Object?> get props => [];
}

class TriageInitial extends TriageState {
  const TriageInitial();
}

class TriageLoading extends TriageState {
  const TriageLoading();
}

class TriageSuccess extends TriageState {
  final TriageResult result;
  const TriageSuccess({required this.result});

  @override
  List<Object?> get props => [result];
}

class TriageError extends TriageState {
  final String message;
  const TriageError({required this.message});

  @override
  List<Object?> get props => [message];
}

class TriageHistoryLoaded extends TriageState {
  final List<TriageResult> history;
  final bool isLoading;

  const TriageHistoryLoaded({
    required this.history,
    this.isLoading = false,
  });

  @override
  List<Object?> get props => [history, isLoading];
}

class TriageHistoryLoading extends TriageState {
  const TriageHistoryLoading();

  @override
  List<Object?> get props => [];
}
