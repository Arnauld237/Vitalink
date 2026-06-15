import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../features/profil/domain/entities/profil_entity.dart';

/// Service pour la génération de PDF (Pass Santé, Plan de soins)
class PDFService {
  /// Génère le PDF du Plan de Soins
  Future<void> generateCarePlanPDF({
    required ProfilEntity profil,
    required List<Map<String, dynamic>> medications,
    required List<String> conseils,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader(profil),
          pw.SizedBox(height: 20),
          _buildPatientInfo(profil),
          pw.SizedBox(height: 20),
          _buildMedicationsSection(medications),
          pw.SizedBox(height: 20),
          _buildConseilsSection(conseils),
          pw.SizedBox(height: 40),
          _buildFooter(),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Plan_de_soins_${profil.nom}_${profil.prenom}.pdf',
    );
  }

  /// Génère le PDF du Pass Santé (Format Carte)
  Future<void> generatePassSantePDF({
    required ProfilEntity profil,
    required String qrData,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(85.6 * PdfPageFormat.mm, 54 * PdfPageFormat.mm),
        build: (pw.Context context) => pw.Container(
          padding: const pw.EdgeInsets.all(5),
          child: pw.Row(
            children: [
              pw.Expanded(
                flex: 2,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text('PASS SANTÉ VITALINK', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8)),
                    pw.Divider(thickness: 0.5),
                    pw.Text('${profil.nom} ${profil.prenom}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Groupe: ${profil.groupeSanguin ?? "N/A"}', style: pw.TextStyle(fontSize: 8)),
                    pw.Text('Allergies: ${profil.allergiesMedicamenteuses.isNotEmpty ? "OUI" : "NON"}', style: pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ),
              pw.Expanded(
                flex: 1,
                child: pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: qrData,
                  width: 40,
                  height: 40,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Pass_Sante_${profil.nom}.pdf',
    );
  }

  pw.Widget _buildHeader(ProfilEntity profil) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'VITALINK - SANTÉCAM',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
              ),
            ),
            pw.Text('Votre suivi médical intelligent'),
          ],
        ),
        pw.Text(
          'PLAN DE SOINS',
          style: pw.TextStyle(
            fontSize: 18,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.red900,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildPatientInfo(ProfilEntity profil) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('PATIENT', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Divider(),
          pw.Row(
            children: [
              pw.Expanded(child: pw.Text('Nom: ${profil.nom}')),
              pw.Expanded(child: pw.Text('Prénom: ${profil.prenom}')),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            children: [
              pw.Expanded(child: pw.Text('Sexe: ${profil.sexe ?? "N/A"}')),
              pw.Expanded(child: pw.Text('Groupe Sanguin: ${profil.groupeSanguin ?? "Inconnu"}')),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildMedicationsSection(List<Map<String, dynamic>> medications) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('TRAITEMENTS EN COURS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          headers: ['Médicament', 'Dosage', 'Fréquence', 'Durée'],
          data: medications.map((m) => [
            m['nom'] ?? '',
            m['dosage'] ?? '',
            m['frequence'] ?? '',
            m['duree'] ?? '',
          ]).toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
          cellHeight: 30,
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.center,
            2: pw.Alignment.center,
            3: pw.Alignment.center,
          },
        ),
      ],
    );
  }

  pw.Widget _buildConseilsSection(List<String> conseils) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('CONSEILS ET RECOMMANDATIONS', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
        pw.SizedBox(height: 10),
        ...conseils.map((c) => pw.Bullet(text: c)),
      ],
    );
  }

  pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Généré le ${DateTime.now().toString().substring(0, 16)}'),
            pw.Text('VitaLink - Document officiel'),
          ],
        ),
      ],
    );
  }
}
