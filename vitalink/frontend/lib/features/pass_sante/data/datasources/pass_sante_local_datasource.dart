import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/pass_sante_model.dart';

abstract class PassSanteLocalDataSource {
  Future<void> savePassSante(PassSanteModel pass);
  Future<PassSanteModel?> getPassSante();
  String generateQRData(PassSanteModel pass);
}

class PassSanteLocalDataSourceImpl implements PassSanteLocalDataSource {
  final Box<dynamic> _box;

  PassSanteLocalDataSourceImpl({Box<dynamic>? box}) 
      : _box = box ?? Hive.box<dynamic>('pass_sante');

  @override
  Future<void> savePassSante(PassSanteModel pass) async {
    await _box.put('current_pass', pass.toJson());
  }

  @override
  Future<PassSanteModel?> getPassSante() async {
    final data = _box.get('current_pass');
    if (data == null) return null;
    return PassSanteModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  @override
  String generateQRData(PassSanteModel pass) {
    // Génération d'une page HTML minimaliste autonome
    final html = '''
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pass Santé VitaLink</title>
    <style>
        body { font-family: sans-serif; padding: 20px; background: #f5f5f0; color: #0d0d0d; }
        .card { background: white; border-radius: 12px; padding: 16px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); border-top: 5px solid #A32D2D; }
        h1 { color: #A32D2D; font-size: 20px; margin-top: 0; }
        .urgent { color: #A32D2D; font-weight: bold; }
        .section { margin-bottom: 12px; }
        .label { font-size: 12px; color: #5f5e5a; text-transform: uppercase; }
        .value { font-size: 16px; font-weight: bold; }
    </style>
</head>
<body>
    <div class="card">
        <h1>🚨 URGENCE VITALINK</h1>
        <div class="section">
            <div class="label">Patient</div>
            <div class="value">${pass.patientPrenom} ${pass.patientNom}</div>
        </div>
        <div class="section">
            <div class="label">Groupe Sanguin</div>
            <div class="value urgent">${pass.groupeSanguin}</div>
        </div>
        <div class="section">
            <div class="label">Allergies</div>
            <div class="value urgent">${pass.allergies.join(', ')}</div>
        </div>
        <div class="section">
            <div class="label">Traitements</div>
            <div class="value">${pass.traitements.join(', ')}</div>
        </div>
        <div class="section">
            <div class="label">Contact d'urgence</div>
            <div class="value">${pass.contactUrgence['nom']} : ${pass.contactUrgence['telephone']}</div>
        </div>
    </div>
</body>
</html>
''';
    final bytes = utf8.encode(html);
    final base64Html = base64.encode(bytes);
    return 'data:text/html;base64,$base64Html';
  }
}
