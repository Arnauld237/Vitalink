import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/rappel_medicament.dart';

/// Page de suivi des maladies chroniques
/// 
/// Fonctionnalités :
/// - Rappels de médicaments
/// - Journal des prises
/// - Graphiques d'évolution
/// - Calendrier des rendez-vous
class SuiviPage extends StatelessWidget {
  const SuiviPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suivi de santé'),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Ajouter une mesure
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rappel de médicament
            const RappelMedicament(
              nomMedicament: 'Metformine',
              dosage: '500mg - 2 comprimés',
              heurePrevue: '08:00',
            ),

            const SizedBox(height: 24),

            // Médicaments du jour
            _buildMedicamentsSection(),

            const SizedBox(height: 24),

            // Graphiques
            _buildGraphiquesSection(),

            const SizedBox(height: 24),

            // Prochains rendez-vous
            _buildRendezVousSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicamentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Médicaments d\'aujourd\'hui', style: AppTextStyles.h3()),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              RappelMedicamentCompact(
                nomMedicament: 'Metformine',
                dosage: '500mg',
                heure: '08:00',
                estPris: true,
              ),
              const Divider(height: 1),
              RappelMedicamentCompact(
                nomMedicament: 'Amlodipine',
                dosage: '5mg',
                heure: '12:00',
                estPris: true,
              ),
              const Divider(height: 1),
              RappelMedicamentCompact(
                nomMedicament: 'Metformine',
                dosage: '500mg',
                heure: '20:00',
                estPris: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGraphiquesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Évolution', style: AppTextStyles.h3()),
        const SizedBox(height: 12),
        
        // Glycémie
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.water_drop, color: AppColors.rouge),
                    const SizedBox(width: 8),
                    Text('Glycémie', style: AppTextStyles.titreCard()),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 150,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: const [
                            FlSpot(0, 3),
                            FlSpot(1, 2.8),
                            FlSpot(2, 3.2),
                            FlSpot(3, 2.9),
                            FlSpot(4, 3.1),
                            FlSpot(5, 2.7),
                            FlSpot(6, 2.8),
                          ],
                          isCurved: true,
                          color: AppColors.rouge,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.rouge.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Tension artérielle
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.favorite, color: AppColors.bleu),
                    const SizedBox(width: 8),
                    Text('Tension artérielle', style: AppTextStyles.titreCard()),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 150,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: const [
                            FlSpot(0, 12),
                            FlSpot(1, 11.8),
                            FlSpot(2, 12.2),
                            FlSpot(3, 11.9),
                            FlSpot(4, 12.1),
                            FlSpot(5, 11.7),
                            FlSpot(6, 11.9),
                          ],
                          isCurved: true,
                          color: AppColors.bleu,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.bleu.withOpacity(0.1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRendezVousSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Prochains rendez-vous', style: AppTextStyles.h3()),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.violetClair,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.calendar_today, color: AppColors.violet),
                ),
                title: Text('Dr. Kouam', style: AppTextStyles.corpsGras()),
                subtitle: Text('Médecin généraliste', style: AppTextStyles.legende()),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('15 Juin', style: AppTextStyles.corpsGras(color: AppColors.violet)),
                    Text('09:30', style: AppTextStyles.legende()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
