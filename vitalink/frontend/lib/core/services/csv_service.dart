import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Service pour l'exportation de données en CSV
class CSVService {
  /// Exporte une liste de maps en CSV et propose le partage
  Future<void> exportToCSV({
    required String filename,
    required List<String> headers,
    required List<List<dynamic>> rows,
  }) async {
    final buffer = StringBuffer();
    
    // Ajouter les en-têtes
    buffer.writeln(headers.join(','));
    
    // Ajouter les lignes
    for (final row in rows) {
      buffer.writeln(row.map((e) => '"$e"').join(','));
    }
    
    // Sauvegarder dans un fichier temporaire
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$filename.csv');
    await file.writeAsString(buffer.toString());
    
    // Partager le fichier
    await Share.shareXFiles([XFile(file.path)], text: 'Export $filename');
  }
}
