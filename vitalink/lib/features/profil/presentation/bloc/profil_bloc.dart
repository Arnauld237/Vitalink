import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/profil_entity.dart';
import '../../domain/usecases/get_profil.dart';
import '../../domain/usecases/update_profil.dart';

part 'profil_event.dart';
part 'profil_state.dart';

/// BLoC pour la gestion du profil
class ProfilBloc extends Bloc<ProfilEvent, ProfilState> {
  final GetProfilUseCase _getProfil;
  final UpdateProfilUseCase _updateProfil;

  ProfilBloc({
    required GetProfilUseCase getProfil,
    required UpdateProfilUseCase updateProfil,
  })  : _getProfil = getProfil,
        _updateProfil = updateProfil,
        super(const ProfilInitial()) {
    on<ProfilLoaded>(_onLoaded);
    on<ProfilUpdated>(_onUpdated);
  }

  Future<void> _onLoaded(
    ProfilLoaded event,
    Emitter<ProfilState> emit,
  ) async {
    emit(const ProfilLoading());
    
    final result = await _getProfil();
    
    result.fold(
      (failure) => emit(ProfilError(message: failure.message)),
      (profil) => emit(ProfilSuccess(profil: profil)),
    );
  }

  Future<void> _onUpdated(
    ProfilUpdated event,
    Emitter<ProfilState> emit,
  ) async {
    emit(const ProfilLoading());
    
    final result = await _updateProfil(event.params);
    
    result.fold(
      (failure) => emit(ProfilError(message: failure.message)),
      (profil) => emit(ProfilSuccess(profil: profil)),
    );
  }
}
