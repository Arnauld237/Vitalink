import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vitalink/core/usecases/usecase.dart';
import 'package:vitalink/features/triage/domain/entities/triage_result.dart';
import 'package:vitalink/features/triage/domain/usecases/analyse_symptomes.dart';
import 'package:vitalink/features/triage/domain/usecases/get_triage_history.dart';

part 'triage_event.dart';
part 'triage_state.dart';

class TriageBloc extends Bloc<TriageEvent, TriageState> {
  TriageBloc({
    required AnalyseSymptomesUseCase analyseSymptomes,
    required GetTriageHistoryUseCase getTriageHistory,
  })  : _analyseSymptomes = analyseSymptomes,
        _getTriageHistory = getTriageHistory,
        super(const TriageInitial()) {
    on<TriageAnalyseRequested>(_onAnalyseRequested);
    on<TriageHistoryRequested>(_onHistoryRequested);
  }

  final AnalyseSymptomesUseCase _analyseSymptomes;
  final GetTriageHistoryUseCase _getTriageHistory;

  Future<void> _onAnalyseRequested(
    TriageAnalyseRequested event,
    Emitter<TriageState> emit,
  ) async {
    emit(const TriageLoading());

    final result = await _analyseSymptomes(
      AnalyseSymptomesParams(
        symptomes: event.symptomes,
        profilPatient: event.profilPatient,
      ),
    );

    result.fold(
      (failure) => emit(TriageError(message: failure.message)),
      (triageResult) => emit(TriageSuccess(result: triageResult)),
    );
  }

  Future<void> _onHistoryRequested(
    TriageHistoryRequested event,
    Emitter<TriageState> emit,
  ) async {
    emit(const TriageHistoryLoading());

    final result = await _getTriageHistory(const NoParams());

    result.fold(
      (failure) => emit(const TriageHistoryLoaded(history: [])),
      (history) => emit(TriageHistoryLoaded(history: history)),
    );
  }
}
