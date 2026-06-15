import 'package:equatable/equatable.dart';

enum TriageLevel {
  benin,
  modere,
  urgent,
}

class TriageResult extends Equatable {
  final String id;
  final String patientId;
  final DateTime date;
  final String symptomesDecrits;
  final TriageLevel niveau;
  final String resume;
  final List<String> conseilsImmediats;
  final List<String> facteursRisque;
  final String modelUtilise;

  const TriageResult({
    required this.id,
    required this.patientId,
    required this.date,
    required this.symptomesDecrits,
    required this.niveau,
    required this.resume,
    required this.conseilsImmediats,
    required this.facteursRisque,
    required this.modelUtilise,
  });

  @override
  List<Object?> get props => [
        id,
        patientId,
        date,
        symptomesDecrits,
        niveau,
        resume,
        conseilsImmediats,
        facteursRisque,
        modelUtilise,
      ];
}
