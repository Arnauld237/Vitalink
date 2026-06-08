import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/widgets/bouton_sos.dart';
import '../../../../core/widgets/bouton_tts.dart';
import '../../../../core/widgets/champ_saisie_vocale.dart';
import '../../../../core/widgets/niveau_triage_badge.dart';
import '../../../profil/domain/entities/profil_entity.dart';
import '../../../profil/presentation/bloc/profil_bloc.dart';
import '../../domain/entities/triage_result.dart';
import '../bloc/triage_bloc.dart';

class TriagePage extends StatelessWidget {
  const TriagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<TriageBloc>()),
        BlocProvider(create: (context) => getIt<ProfilBloc>()..add(const ProfilLoaded())),
      ],
      child: const TriageView(),
    );
  }
}

class TriageView extends StatefulWidget {
  const TriageView({super.key});

  @override
  State<TriageView> createState() => _TriageViewState();
}

class _TriageViewState extends State<TriageView> {
  final _symptomesController = TextEditingController();
  TriageResult? _lastResult;
  bool _showHistory = false;
  ProfilEntity? _profil;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TriageBloc>().add(const TriageHistoryRequested());
      }
    });
  }

  @override
  void dispose() {
    _symptomesController.dispose();
    super.dispose();
  }

  /// Récupère le profil patient depuis ProfilBloc (données réelles)
  Map<String, dynamic> _getProfilPatient() {
    if (_profil == null) {
      return _getDefaultProfil();
    }

    final p = _profil!;

    // Construire la liste des pathologies chroniques
    final pathologies = <String>[];
    if (p.hasDiabete) pathologies.add('Diabète');
    if (p.hasHypertension) pathologies.add('Hypertension');
    if (p.hasVIH) pathologies.add('VIH');
    if (p.hasTuberculose) pathologies.add('Tuberculose');
    if (p.hasAsthme) pathologies.add('Asthme');
    if (p.hasEpilepsie) pathologies.add('Épilepsie');
    pathologies.addAll(p.autresPathologies);

    // Construire la liste des antécédents
    final antecedents = <String>[
      ...p.antecedentsMedicaux,
    ];

    // Construire la liste des allergies
    final allergies = <String>[
      ...p.allergiesMedicamenteuses,
      ...p.allergiesAlimentaires,
    ];

    return {
      'sexe': p.sexe ?? 'Non précisé',
      'age': p.age?.toString() ?? 'Non précisé',
      'prenom': p.prenom,
      'nom': p.nom,
      'groupeSanguin': p.groupeSanguin ?? 'Inconnu',
      'antecedents': antecedents.isNotEmpty ? antecedents.join(', ') : 'Aucun',
      'pathologiesChroniques': pathologies.isNotEmpty ? pathologies.join(', ') : 'Aucune',
      'allergies': allergies,
      'traitements': p.traitementsEnCours.map((t) => t.nom).toList(),
    };
  }

  /// Profil par défaut si aucun profil chargé
  Map<String, dynamic> _getDefaultProfil() {
    return {
      'sexe': 'Non précisé',
      'age': 'Non précisé',
      'prenom': 'Patient',
      'nom': '',
      'groupeSanguin': 'Inconnu',
      'antecedents': 'Non renseigné',
      'pathologiesChroniques': 'Non renseigné',
      'allergies': <String>[],
      'traitements': <String>[],
    };
  }

  void _analyserSymptomes(BuildContext context) {
    final symptomes = _symptomesController.text.trim();
    if (symptomes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez décrire vos symptômes'),
          backgroundColor: AppColors.rouge,
        ),
      );
      return;
    }
    final profilPatient = _getProfilPatient();
    context.read<TriageBloc>().add(
      TriageAnalyseRequested(symptomes: symptomes, profilPatient: profilPatient),
    );
  }

  NiveauTriage _mapLevel(TriageLevel level) {
    switch (level) {
      case TriageLevel.urgent: return NiveauTriage.urgent;
      case TriageLevel.modere: return NiveauTriage.modere;
      case TriageLevel.benin: return NiveauTriage.benin;
    }
  }

  Color _niveauCouleur(TriageLevel level) {
    switch (level) {
      case TriageLevel.urgent: return AppColors.rouge;
      case TriageLevel.modere: return AppColors.ambre;
      case TriageLevel.benin: return AppColors.vert;
    }
  }

  IconData _niveauIcone(TriageLevel level) {
    switch (level) {
      case TriageLevel.urgent: return Icons.emergency;
      case TriageLevel.modere: return Icons.warning_amber_rounded;
      case TriageLevel.benin: return Icons.check_circle;
    }
  }

  String _formaterDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inHours < 1) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Triage Intelligent'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showHistory ? Icons.close_fullscreen : Icons.history),
            tooltip: _showHistory ? 'Fermer l\'historique' : 'Historique',
            onPressed: () => setState(() => _showHistory = !_showHistory),
          ),
        ],
      ),
      body: BlocConsumer<TriageBloc, TriageState>(
        listener: (context, state) {
          if (state is TriageSuccess) {
            _lastResult = state.result;
            _symptomesController.clear();
            context.read<TriageBloc>().add(const TriageHistoryRequested());
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Triage complété avec succès'),
                backgroundColor: AppColors.vert,
              ),
            );
          } else if (state is TriageError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Erreur: ${state.message}'),
                backgroundColor: AppColors.rouge,
              ),
            );
          }
        },
        builder: (context, state) {
          if (_showHistory) {
            return _buildHistoryView(context, state);
          }
          return _buildMainView(context, state);
        },
      ),
    );
  }

  // ===================================================================
  // Vue principale (saisie + résultat)
  // ===================================================================

  Widget _buildMainView(BuildContext context, Object state) {
    final isLoading = state is TriageLoading;
    final triageResult = state is TriageSuccess ? state.result : _lastResult;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card d'information + profil patient
          _buildPatientInfoCard(),

          const SizedBox(height: 24),

          // Saisie des symptômes
          Text('Décrivez vos symptômes', style: AppTextStyles.h3()),
          const SizedBox(height: 8),

          TextField(
            controller: _symptomesController,
            decoration: InputDecoration(
              hintText: 'Ex: Fièvre, toux depuis 3 jours...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.edit),
            ),
            maxLines: 4,
            minLines: 2,
            textInputAction: TextInputAction.newline,
          ),

          const SizedBox(height: 12),

          ChampSaisieVocale(
            controller: _symptomesController,
            hintText: 'Ou dictez vos symptômes...',
          ),

          const SizedBox(height: 24),

          // Bouton d'analyse
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : () => _analyserSymptomes(context),
              icon: isLoading
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.search),
              label: Text(isLoading ? 'Analyse en cours...' : 'Analyser mes symptômes'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Résultat du triage
          if (triageResult != null) ...[
            Text('Résultat du triage', style: AppTextStyles.h3()),
            const SizedBox(height: 12),
            _buildResultCard(triageResult),
            const SizedBox(height: 16),
            _buildRecommendations(triageResult),
          ],

          const SizedBox(height: 24),

          // Bouton SOS
          Center(
            child: Column(
              children: [
                Text('En cas d\'urgence', style: AppTextStyles.h3()),
                const SizedBox(height: 16),
                const BoutonSOS(size: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Carte d'information patient avec les vraies données du ProfilBloc
  Widget _buildPatientInfoCard() {
    return BlocListener<ProfilBloc, ProfilState>(
      listener: (context, state) {
        if (state is ProfilSuccess && state.profil != null) {
          setState(() => _profil = state.profil);
        }
      },
      child: Card(
        color: AppColors.bleuClair,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.bleu,
                child: Text(
                  _profil?.prenom.isNotEmpty == true
                      ? _profil!.prenom[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Infos patient
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profil != null
                          ? '${_profil!.prenom} ${_profil!.nom}'
                          : 'Patient',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.bleu,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _buildPatientResume(),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.texteSecondaire,
                      ),
                    ),
                  ],
                ),
              ),

              // Groupe sanguin
              if (_profil?.groupeSanguin != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.rougeClair,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _profil!.groupeSanguin!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.rouge,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Résumé médical du patient pour l'affichage
  String _buildPatientResume() {
    if (_profil == null) return 'Profil non chargé';

    final p = _profil!;
    final parts = <String>[];

    if (p.sexe != null && p.age != null) {
      parts.add('${p.sexe}, ${p.age} ans');
    }

    // Pathologies principales
    final pathologies = <String>[];
    if (p.hasDiabete) pathologies.add('Diabète');
    if (p.hasHypertension) pathologies.add('HTA');
    if (p.hasAsthme) pathologies.add('Asthme');
    if (p.hasVIH) pathologies.add('VIH');

    if (pathologies.isNotEmpty) {
      parts.add(pathologies.join(', '));
    }

    // Allergies
    final allergies = <String>[
      ...p.allergiesMedicamenteuses,
      ...p.allergiesAlimentaires,
    ];
    if (allergies.isNotEmpty) {
      parts.add('Allergie: ${allergies.join(', ')}');
    }

    return parts.isNotEmpty ? parts.join(' • ') : 'Aucune info médicale';
  }

  Widget _buildResultCard(TriageResult result) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Niveau: ', style: TextStyle(fontWeight: FontWeight.bold)),
                NiveauTriageBadge(niveau: _mapLevel(result.niveau)),
                const Spacer(),
                BoutonTTSInline(
                  text: '${result.niveau == TriageLevel.urgent ? "Niveau urgent" : result.niveau == TriageLevel.modere ? "Niveau modéré" : "Niveau bénin"}. ${result.resume}. Conseils: ${result.conseilsImmediats.join(". ")}',
                  ttsService: getIt<TTSService>(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(result.resume, style: AppTextStyles.corps()),
            const SizedBox(height: 12),
            if (result.facteursRisque.isNotEmpty) ...[
              const Text('Facteurs de risque:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              for (final facteur in result.facteursRisque)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.circle_outlined, size: 8),
                      const SizedBox(width: 8),
                      Expanded(child: Text(facteur)),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 12),
            Text('Modèle: ${result.modelUtilise}', style: AppTextStyles.legende()),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendations(TriageResult result) {
    return Card(
      color: AppColors.bleuClair,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Conseils immédiats:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            for (final conseil in result.conseilsImmediats)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.bleu, size: 20),
                    const SizedBox(width: 12),
                    Expanded(child: Text(conseil)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.ambreClair,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: AppColors.ambre),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette évaluation ne remplace pas un avis médical.',
                      style: AppTextStyles.legende(color: AppColors.ambre),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================================
  // Vue historique (timeline)
  // ===================================================================

  Widget _buildHistoryView(BuildContext context, Object state) {
    final historyState = state is TriageHistoryLoaded ? state : null;
    final history = historyState?.history ?? [];
    final isLoading = state is TriageHistoryLoading || state is TriageLoading;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history, color: AppColors.bleu),
              const SizedBox(width: 8),
              Text('Historique des triages', style: AppTextStyles.h3()),
              const Spacer(),
              if (history.isNotEmpty)
                Text(
                  '${history.length} résultat${history.length > 1 ? 's' : ''}',
                  style: AppTextStyles.legende(color: AppColors.texteSecondaire),
                ),
            ],
          ),
          const SizedBox(height: 16),

          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (history.isEmpty)
            _buildEmptyHistory()
          else
            _buildTimeline(history),
        ],
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.history_toggle_off, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('Aucun historique', style: AppTextStyles.h3(color: AppColors.texteSecondaire)),
            const SizedBox(height: 8),
            Text(
              'Les résultats de vos triages apparaîtront ici.',
              style: AppTextStyles.corps(color: AppColors.texteDesactive),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(List<TriageResult> history) {
    return Column(
      children: List.generate(history.length, (index) {
        final result = history[index];
        final isFirst = index == 0;
        final isLast = index == history.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 40,
                child: Column(
                  children: [
                    if (!isFirst)
                      Expanded(
                        child: Container(width: 2, color: AppColors.grisClair),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                    Container(
                      width: 14, height: 14,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _niveauCouleur(result.niveau),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: _niveauCouleur(result.niveau).withOpacity(0.3),
                            blurRadius: 6, spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(width: 2, color: AppColors.grisClair),
                      )
                    else
                      const Expanded(child: SizedBox.shrink()),
                  ],
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 4),
                  child: Card(
                    elevation: isFirst ? 3 : 1,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: isFirst
                          ? BorderSide(
                              color: _niveauCouleur(result.niveau).withOpacity(0.3),
                              width: 1.5,
                            )
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      onTap: () => setState(() {
                        _lastResult = result;
                        _showHistory = false;
                      }),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(_niveauIcone(result.niveau), size: 18,
                                    color: _niveauCouleur(result.niveau)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _formaterDate(result.date),
                                    style: AppTextStyles.legende(color: AppColors.texteSecondaire),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: _niveauCouleur(result.niveau).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    result.niveau == TriageLevel.urgent
                                        ? 'URGENT'
                                        : result.niveau == TriageLevel.modere ? 'MODÉRÉ' : 'BÉNIN',
                                    style: TextStyle(
                                      fontSize: 11, fontWeight: FontWeight.w700,
                                      color: _niveauCouleur(result.niveau),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              result.symptomesDecrits,
                              style: AppTextStyles.corps(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.touch_app, size: 12, color: Colors.grey.shade400),
                                const SizedBox(width: 4),
                                Text('Toucher pour voir le détail',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                const Spacer(),
                                Text(result.modelUtilise,
                                    style: TextStyle(fontSize: 10, color: Colors.grey.shade400)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
