import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/csv_service.dart';

/// Tableau de bord santé publique
/// 
/// Réservé aux rôles admin et agent_sante
/// Affiche des statistiques agrégées sur la santé publique
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord santé publique'),
        actions: [
          IconButton(
            onPressed: () => _exporterCSV(context),
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Indicateurs clés
            _buildKPIsSection(),

            const SizedBox(height: 24),

            // Graphique des cas par région
            _buildCasParRegionSection(),

            const SizedBox(height: 24),

            // Évolution des cas
            _buildEvolutionSection(),

            const SizedBox(height: 24),

            // Taux d'observance
            _buildObservanceSection(),

            const SizedBox(height: 24),

            // Déserts médicaux
            _buildDesertsMedicauxSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildKPIsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Indicateurs clés', style: AppTextStyles.h3()),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildKPICard(
                '1,234',
                'Utilisateurs actifs',
                Icons.people,
                AppColors.bleu,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKPICard(
                '89%',
                'Taux d\'observance',
                Icons.trending_up,
                AppColors.vert,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildKPICard(
                '456',
                'Consultations ce mois',
                Icons.medical_services,
                AppColors.violet,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKPICard(
                '23',
                'Alertes SOS',
                Icons.emergency,
                AppColors.rouge,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKPICard(String valeur, String label, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(valeur, style: AppTextStyles.h2(color: color)),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.legende()),
          ],
        ),
      ),
    );
  }

  Widget _buildCasParRegionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cas par région', style: AppTextStyles.h3()),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const regions = ['C', 'L', 'N', 'O', 'S'];
                          if (value < 0 || value >= regions.length) {
                            return const SizedBox();
                          }
                          return Text(
                            regions[value.toInt()],
                            style: AppTextStyles.legende(),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _buildBarGroup(0, 45, AppColors.bleu),
                    _buildBarGroup(1, 62, AppColors.vert),
                    _buildBarGroup(2, 38, AppColors.ambre),
                    _buildBarGroup(3, 55, AppColors.violet),
                    _buildBarGroup(4, 72, AppColors.rouge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 30,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(4),
          ),
        ),
      ],
    );
  }

  Widget _buildEvolutionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Évolution des cas (7 jours)', style: AppTextStyles.h3()),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 20),
                        FlSpot(1, 25),
                        FlSpot(2, 22),
                        FlSpot(3, 30),
                        FlSpot(4, 28),
                        FlSpot(5, 35),
                        FlSpot(6, 32),
                      ],
                      isCurved: true,
                      color: AppColors.rouge,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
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
    );
  }

  Widget _buildObservanceSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Taux d\'observance par pathologie', style: AppTextStyles.h3()),
            const SizedBox(height: 16),
            _buildObservanceItem('Diabète', 0.92, AppColors.bleu),
            const SizedBox(height: 12),
            _buildObservanceItem('Hypertension', 0.85, AppColors.vert),
            const SizedBox(height: 12),
            _buildObservanceItem('VIH/SIDA', 0.95, AppColors.violet),
            const SizedBox(height: 12),
            _buildObservanceItem('Tuberculose', 0.78, AppColors.ambre),
          ],
        ),
      ),
    );
  }

  Widget _buildObservanceItem(String pathologie, double taux, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(pathologie, style: AppTextStyles.corps()),
            Text(
              '${(taux * 100).toInt()}%',
              style: AppTextStyles.corpsGras(color: color),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: taux,
          backgroundColor: AppColors.grisClair,
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildDesertsMedicauxSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: AppColors.rouge),
                const SizedBox(width: 8),
                Text('Déserts médicaux', style: AppTextStyles.h3()),
              ],
            ),
            const SizedBox(height: 16),
            _buildDesertItem('Arrondissement de Mfou', '12 km du dispensaire le plus proche'),
            const Divider(),
            _buildDesertItem('Arrondissement d\'Akonolinga', '18 km de l\'hôpital le plus proche'),
            const Divider(),
            _buildDesertItem('Arrondissement d\'Obala', '15 km du centre de santé le plus proche'),
          ],
        ),
      ),
    );
  }

  Widget _buildDesertItem(String zone, String distance) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: AppColors.rouge, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(zone, style: AppTextStyles.corpsGras()),
                Text(distance, style: AppTextStyles.legende()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _exporterCSV(BuildContext context) async {
    final headers = ['Région', 'Nombre de cas', 'Taux d\'observance'];
    final rows = [
      ['Centre', 45, '92%'],
      ['Littoral', 62, '85%'],
      ['Nord', 38, '78%'],
      ['Ouest', 55, '88%'],
      ['Sud', 72, '90%'],
    ];

    try {
      await getIt<CSVService>().exportToCSV(
        filename: 'statistiques_sante_publique',
        headers: headers,
        rows: rows,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'export: $e')),
      );
    }
  }
}
