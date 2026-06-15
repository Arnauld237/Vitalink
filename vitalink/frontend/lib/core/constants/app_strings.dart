/// Clés des strings pour l'internationalisation
/// Les valeurs réelles sont dans les fichiers ARB (lib/l10n/)
class AppStrings {
  AppStrings._();

  // Général
  static const String appName = 'VitaLink';
  static const String appSubtitle = 'SantéCam';
  static const String ok = 'ok';
  static const String annuler = 'annuler';
  static const String confirmer = 'confirmer';
  static const String continuer = 'continuer';
  static const String retour = 'retour';
  static const String suivant = 'suivant';
  static const String terminer = 'terminer';
  static const String sauvegarder = 'sauvegarder';
  static const String modifier = 'modifier';
  static const String supprimer = 'supprimer';
  static const String charger = 'charger';
  static const String actualiser = 'actualiser';
  static const String reessayer = 'reessayer';
  static const String voirPlus = 'voirPlus';
  static const String voirMoins = 'voirMoins';

  // Navigation
  static const String accueil = 'accueil';
  static const String profil = 'profil';
  static const String carte = 'carte';
  static const String suivi = 'suivi';
  static const String urgence = 'urgence';

  // Authentification
  static const String connexion = 'connexion';
  static const String inscription = 'inscription';
  static const String deconnexion = 'deconnexion';
  static const String email = 'email';
  static const String motDePasse = 'motDePasse';
  static const String confirmerMotDePasse = 'confirmerMotDePasse';
  static const String motDePasseOublie = 'motDePasseOublie';
  static const String numeroTelephone = 'numeroTelephone';
  static const String codeVerification = 'codeVerification';
  static const String renvoyerCode = 'renvoyerCode';

  // Profil médical
  static const String nom = 'nom';
  static const String prenom = 'prenom';
  static const String dateNaissance = 'dateNaissance';
  static const String sexe = 'sexe';
  static const String homme = 'homme';
  static const String femme = 'femme';
  static const String groupeSanguin = 'groupeSanguin';
  static const String rhesus = 'rhesus';
  static const String allergies = 'allergies';
  static const String allergiesMedicamenteuses = 'allergiesMedicamenteuses';
  static const String allergiesAlimentaires = 'allergiesAlimentaires';
  static const String antecedentsMedicaux = 'antecedentsMedicaux';
  static const String traitementsEnCours = 'traitementsEnCours';
  static const String medecinTraitant = 'medecinTraitant';
  static const String contactUrgence = 'contactUrgence';
  static const String contactUrgenceNom = 'contactUrgenceNom';
  static const String contactUrgenceTelephone = 'contactUrgenceTelephone';

  // Triage IA
  static const String triageTitre = 'triageTitre';
  static const String triageDescription = 'triageDescription';
  static const String triageSaisieSymptomes = 'triageSaisieSymptomes';
  static const String triageSaisieVocale = 'triageSaisieVocale';
  static const String triageQuestionnaire = 'triageQuestionnaire';
  static const String triageAnalyser = 'triageAnalyser';
  static const String triageResultat = 'triageResultat';
  static const String triageNiveauBenin = 'triageNiveauBenin';
  static const String triageNiveauModere = 'triageNiveauModere';
  static const String triageNiveauUrgent = 'triageNiveauUrgent';
  static const String triageConseils = 'triageConseils';
  static const String triageConsulterMedecin = 'triageConsulterMedecin';
  static const String triageAvertissement = 'triageAvertissement';

  // SOS
  static const String sosTitre = 'sosTitre';
  static const String sosDescription = 'sosDescription';
  static const String sosMaintenir = 'sosMaintenir';
  static const String sosCompteRebours = 'sosCompteRebours';
  static const String sosAppel119 = 'sosAppel119';
  static const String sosPositionEnvoyee = 'sosPositionEnvoyee';
  static const String sosSMSEnvoye = 'sosSMSEnvoye';
  static const String sosAlerteAnnulee = 'sosAlerteAnnulee';
  static const String sosPassSante = 'sosPassSante';
  static const String sosHorsLigne = 'sosHorsLigne';
  static const String sosHorsLigneMessage = 'sosHorsLigneMessage';

  // Pass Santé
  static const String passSanteTitre = 'passSanteTitre';
  static const String passSanteDescription = 'passSanteDescription';
  static const String passSanteAJour = 'passSanteAJour';
  static const String passSanteMettreAJour = 'passSanteMettreAJour';
  static const String passSanteExporter = 'passSanteExporter';
  static const String passSanteImprimer = 'passSanteImprimer';
  static const String passSantePartager = 'passSantePartager';
  static const String passSanteAutocollant = 'passSanteAutocollant';
  static const String passSanteCarte = 'passSanteCarte';
  static const String passSanteConfidentialite = 'passSanteConfidentialite';
  static const String passSanteConfidentialiteMessage =
      'passSanteConfidentialiteMessage';
  static const String passSanteDonneesIncluses = 'passSanteDonneesIncluses';

  // Carte santé
  static const String carteTitre = 'carteTitre';
  static const String carteRechercher = 'carteRechercher';
  static const String carteFiltres = 'carteFiltres';
  static const String carteHopitaux = 'carteHopitaux';
  static const String carteDispensaires = 'carteDispensaires';
  static const String cartePharmacies = 'cartePharmacies';
  static const String carteDistance = 'carteDistance';
  static const String carteItineraire = 'carteItineraire';
  static const String carteAppeler = 'carteAppeler';
  static const String carteHoraires = 'carteHoraires';
  static const String carteServices = 'carteServices';
  static const String carteGardeNuit = 'carteGardeNuit';
  static const String carteOuvert = 'carteOuvert';
  static const String carteFerme = 'carteFerme';

  // Suivi chronique
  static const String suiviTitre = 'suiviTitre';
  static const String suiviMedicaments = 'suiviMedicaments';
  static const String suiviPrise = 'suiviPrise';
  static const String suiviPriseConfirmee = 'suiviPriseConfirmee';
  static const String suiviRappel = 'suiviRappel';
  static const String suiviMesures = 'suiviMesures';
  static const String suiviGlycemie = 'suiviGlycemie';
  static const String suiviTension = 'suiviTension';
  static const String suiviPoids = 'suiviPoids';
  static const String suiviTemperature = 'suiviTemperature';
  static const String suiviGraphique = 'suiviGraphique';
  static const String suiviObservance = 'suiviObservance';
  static const String suiviRendezVous = 'suiviRendezVous';
  static const String suiviAlerteObservance = 'suiviAlerteObservance';

  // Téléconsultation
  static const String teleconsultationTitre = 'teleconsultationTitre';
  static const String teleconsultationDemarrer = 'teleconsultationDemarrer';
  static const String teleconsultationAttente = 'teleconsultationAttente';
  static const String teleconsultationOrdonnance = 'teleconsultationOrdonnance';
  static const String teleconsultationPartager = 'teleconsultationPartager';

  // Prévention
  static const String preventionTitre = 'preventionTitre';
  static const String preventionAlertes = 'preventionAlertes';
  static const String preventionVaccins = 'preventionVaccins';
  static const String preventionConseils = 'preventionConseils';

  // États
  static const String etatHorsLigne = 'etatHorsLigne';
  static const String etatEnLigne = 'etatEnLigne';
  static const String etatChargement = 'etatChargement';
  static const String etatErreur = 'etatErreur';
  static const String etatVide = 'etatVide';

  // Plan de soins
  static const String planSoinsTitre = 'planSoinsTitre';

  // Dashboard
  static const String dashboardTitre = 'dashboardTitre';

  // Erreurs
  static const String erreurReseau = 'erreurReseau';
  static const String erreurServeur = 'erreurServeur';
  static const String erreurLocalisation = 'erreurLocalisation';
  static const String erreurAuthentification = 'erreurAuthentification';
  static const String erreurStockage = 'erreurStockage';
  static const String erreurGenerique = 'erreurGenerique';
  static const String erreurPermission = 'erreurPermission';
}
