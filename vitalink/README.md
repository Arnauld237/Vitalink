# VitaLink / SantéCam

Application mobile Flutter de suivi médical assisté par intelligence artificielle, conçue pour les populations camerounaises.

## 🎯 Objectifs

VitaLink adresse les défis suivants du système de santé camerounais :
- Déserts médicaux
- Abandon thérapeutique
- Automédication
- Accès tardif aux urgences
- Méconnaissance des structures sanitaires disponibles

## 📱 Modules fonctionnels

1. **Profil médical du patient** - Gestion complète des informations médicales
2. **Triage intelligent par IA** - Évaluation des symptômes avec Gemini
3. **Suivi des maladies chroniques** - Diabète, hypertension, VIH, tuberculose, asthme
4. **Téléconsultation IA + médecin** - Visioconférence avec Jitsi Meet
5. **Bouton SOS + appel au 119** - Déclenchement d'urgence avec géolocalisation
6. **Carte géolocalisée des services de santé** - OpenStreetMap sans clé API
7. **Prévention et alertes épidémiques** - Notifications push personnalisées
8. **Plan de soins et ordonnance numérique** - PDF généré et partageable
9. **Tableau de bord de santé publique** - Statistiques pour agents de santé
10. **Pass Santé Physique — QR Code d'urgence** - Données médicales vitales accessibles hors-ligne

## 🏗️ Architecture

Le projet suit la **Clean Architecture** avec :
- **Domain** : Entités, repositories abstraits, use cases
- **Data** : Modèles, datasources, repositories implémentés
- **Presentation** : BLoC/Cubit, pages, widgets

### Stack technique

| Couche | Technologie |
|--------|-------------|
| Framework | Flutter 3.22+ / Dart 3.4+ |
| State Management | flutter_bloc |
| Navigation | go_router |
| Backend | Supabase (Auth, DB, Storage, Realtime) |
| IA | Google Gemini 1.5 Flash |
| Cartographie | flutter_map (OpenStreetMap) |
| Stockage local | Hive |
| Injection de dépendances | get_it + injectable |

## 🚀 Démarrage

### Prérequis

- Flutter 3.22.0 ou supérieur
- Dart 3.4.0 ou supérieur
- Compte Supabase
- Clé API Gemini (gratuite)

### Installation

1. Cloner le repository
```bash
git clone https://github.com/votre-org/vitalink.git
cd vitalink
```

2. Installer les dépendances
```bash
flutter pub get
```

3. Configurer les variables d'environnement
```bash
cp .env.example .env
# Éditer .env avec vos clés API
```

4. Configurer les clés API dans le fichier .env

5. Générer le code
```bash
dart run build_runner build --delete-conflicting-outputs
```

6. Lancer l'application
```bash
flutter run
```

## 🧪 Tests

```bash
# Exécuter tous les tests
flutter test

# Avec couverture
flutter test --coverage

# Vérifier le formatage
dart format --set-exit-if-changed .

# Analyse statique
flutter analyze
```

## 📁 Structure du projet

```
lib/
├── core/                    # Utilitaires transversaux
│   ├── constants/          # Couleurs, strings, endpoints
│   ├── errors/             # Failures et Exceptions
│   ├── usecases/           # Classe abstraite UseCase
│   ├── network/            # Client HTTP (Dio)
│   ├── di/                 # Injection de dépendances
│   └── widgets/            # Composants UI réutilisables
├── config/                 # Configuration
│   ├── router/             # GoRouter
│   ├── theme/              # ThemeData Flutter
│   └── widgets/            # Widgets de configuration
├── features/               # Modules fonctionnels
│   ├── auth/               # Authentification
│   ├── profil/             # Profil médical
│   ├── triage/             # Triage IA
│   ├── sos/                # Bouton SOS
│   ├── pass_sante/         # Pass Santé QR
│   ├── carte_sante/        # Carte géolocalisée
│   ├── suivi_chronique/    # Suivi maladies chroniques
│   ├── teleconsultation/   # Téléconsultation
│   ├── prevention/         # Prévention
│   ├── plan_soins/         # Plan de soins
│   └── dashboard/          # Tableau de bord santé publique
└── l10n/                   # Internationalisation
```

## 🌍 Internationalisation

5 langues supportées :
- Français (langue principale)
- Anglais
- Fulfuldé
- Pidgin English
- Ewondo/Beti

## 🔒 Sécurité

- Clés API chiffrées via `envied`
- Données médicales chiffrées dans Hive
- Règles Firestore strictes
- Pass Santé QR jamais stocké dans Firestore (strictement local)
- Conformité Loi camerounaise n° 2010/012

## 📋 Roadmap

| Sprint | Modules | Statut |
|--------|---------|--------|
| S1 | Scaffolding + Core + Auth + Profil | ✅ |
| S2 | Triage IA + SOS + Pass Santé QR | ✅ |
| S3 | Carte + Suivi chronique | ✅ |
| S4 | Téléconsultation + Prévention | ✅ |
| S5 | Plan de soins + Dashboard | ✅ |
| S6 | Internationalisation + Tests | 🚧 |

## 🤝 Contribution

1. Fork le projet
2. Créer une branche (`git checkout -b feature/AmazingFeature`)
3. Commit les changements (`git commit -m 'Add some AmazingFeature'`)
4. Push sur la branche (`git push origin feature/AmazingFeature`)
5. Ouvrir une Pull Request

### Conventions de commit

```
feat(auth): ajouter connexion par téléphone
fix(sos): corriger envoi de position
docs(readme): mettre à jour l'installation
style(theme): ajuster couleurs
test(bloc): ajouter tests du auth_bloc
refactor(core): simplifier injection de dépendances
```

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 🙏 Remerciements

- Google Gemini pour l'API d'intelligence artificielle
- OpenStreetMap pour les tuiles cartographiques gratuites
- La communauté Flutter pour les packages open source

## 📞 Contact

Pour toute question ou suggestion, contactez-nous à :
- Email : contact@vitalink.cm
- Site web : https://vitalink.cm

---

**Fait avec ❤️ au Cameroun**
