import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/triage_result.dart';
import '../../domain/usecases/analyse_symptomes.dart';
import '../../domain/usecases/get_triage_history.dart';

part 'triage_event.dart';
part 'triage_state.dart';

class TriageBloc extends Bloc<TriageEvent, TriageState> {
  final AnalyseSymptomesUseCase _analyseSymptomes;
  final GetTriageHistoryUseCase _getTriageHistory;

  TriageBloc({
    required AnalyseSymptomesUseCase analyseSymptomes,
    required GetTriageHistoryUseCase getTriageHistory,
  })  : _analyseSymptomes = analyseSymptomes,
        _getTriageHistory = getTriageHistory,
        super(TriageInitial()) {
    on<TriageAnalyseRequested>(_onAnalyseRequested);
    on<TriageHistoryRequested>(_onHistoryRequested);
  }

  Future<void> _onAnalyseRequested(
    TriageAnalyseRequested event,
    Emitter<TriageState> emit,
  ) async {
    emit(TriageLoading());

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
    emit(TriageHistoryLoading());

    final result = await _getTriageHistory(const NoParams());

    result.fold(
      (failure) => emit(const TriageHistoryLoaded(history: [])),
      (history) => emit(TriageHistoryLoaded(history: history)),
    );
  }
}
