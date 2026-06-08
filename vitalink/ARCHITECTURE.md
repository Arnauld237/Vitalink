# Architecture VitaLink / SantéCam

Ce document résume les décisions architecturales du projet VitaLink.

## Architecture Globale : Clean Architecture + BLoC

Le projet suit la **Clean Architecture** de Robert C. Martin avec une séparation stricte en trois couches :

```
lib/
├── core/                    # Utilitaires transversaux
│   ├── constants/          # Constantes (couleurs, strings, endpoints)
│   ├── errors/             # Failures et Exceptions
│   ├── usecases/           # Classe abstraite UseCase
│   ├── network/            # Client HTTP (Dio)
│   ├── di/                 # Injection de dépendances (GetIt)
│   └── widgets/            # Composants UI réutilisables
├── config/                 # Configuration
│   ├── router/             # GoRouter
│   ├── theme/              # ThemeData Flutter
│   └── widgets/            # Widgets de configuration (MainShell)
├── features/               # Modules fonctionnels (10 modules)
│   ├── auth/               # Authentification
│   ├── profil/             # Profil médical
│   ├── triage/             # Triage IA (Gemini)
│   ├── sos/                # Bouton SOS + 119
│   ├── pass_sante/         # Pass Santé QR
│   ├── carte_sante/        # Carte géolocalisée
│   ├── suivi_chronique/    # Suivi maladies chroniques
│   ├── teleconsultation/   # Téléconsultation vidéo
│   ├── prevention/         # Prévention et alertes
│   ├── plan_soins/         # Plan de soins PDF
│   └── dashboard/          # Tableau de bord santé publique
└── l10n/                   # Internationalisation (5 langues)
```

## Structure par Feature

Chaque module fonctionnel suit la même structure :

```
feature/
├── domain/
│   ├── entities/           # Objets métier purs
│   ├── repositories/       # Interfaces abstraites
│   └── usecases/           # Un usecase = une action métier
├── data/
│   ├── models/             # Modèles JSON (héritent des entités)
│   ├── datasources/        # Sources de données (Supabase, API, Hive)
│   └── repositories/       # Implémentations concrètes
└── presentation/
    ├── bloc/               # BLoC/Cubit, Events, States
    ├── pages/              # Écrans Flutter
    └── widgets/            # Composants réutilisables de la feature
```

## Règles BLoC Absolues

- **Zéro logique métier dans les widgets**
- Les widgets émettent des Events et consomment des States
- Toute logique vit dans le BLoC via des appels aux UseCases
- Les UseCases ne connaissent pas Flutter — ils manipulent uniquement des entités domain
- Chaque BLoC a ses propres fichiers `_bloc.dart`, `_event.dart`, `_state.dart`
- Utiliser `Equatable` sur tous les Events et States

## Gestion des Erreurs : Either (dartz)

Toute méthode susceptible d'échouer retourne `Either<Failure, T>`.

Hiérarchie des Failures :
- `NetworkFailure` — Problème de connexion
- `ServerFailure` — Erreur serveur
- `LocationFailure` — Problème GPS
- `SOSFailure` — Erreur déclenchement SOS
- `AuthFailure` — Erreur d'authentification
- `StorageFailure` — Erreur de stockage
- `CacheFailure` — Erreur cache Hive
- `AIFailure` — Erreur API Gemini
- `ValidationFailure` — Données invalides
- `PermissionFailure` — Permission refusée
- `UnexpectedFailure` — Erreur non gérée

## Injection de Dépendances

Utilisation de **GetIt** avec **injectable** pour la génération automatique.

Configuration dans `core/di/injection.dart`.

## Navigation

**GoRouter** avec deep linking activé.

Routes principales :
- `/` — Accueil (Triage)
- `/auth/login` — Connexion
- `/auth/register` — Inscription
- `/profil` — Profil médical
- `/triage` — Triage IA
- `/sos` — Bouton SOS (plein écran)
- `/pass-sante` — Pass Santé QR
- `/carte-sante` — Carte géolocalisée
- `/suivi` — Suivi chronique
- `/teleconsultation` — Téléconsultation
- `/prevention` — Prévention
- `/plan-soins` — Plan de soins
- `/dashboard` — Tableau de bord santé publique

## Stratégie Hors-Ligne (Offline-First)

### Disponible sans réseau
- Profil médical complet (Hive chiffré)
- Contacts d'urgence
- Dernier triage effectué
- Carte OSM en cache
- Rappels de médicaments planifiés
- Ordonnances PDF reçues
- **QR Code du Pass Santé** (Hive local — jamais dans Firestore)

### Synchronisation différée
- Journal des prises de médicaments
- Mesures quotidiennes
- Historique des consultations
- SMS d'alerte SOS non envoyés

### Réseau obligatoire
- Triage IA (Gemini)
- Téléconsultation vidéo
- Nouvelles alertes épidémiques
- Tableau de bord temps réel

## Sécurité et Confidentialité

- Clés API dans `.env`, chiffrées via `envied`
- Données médicales chiffrées dans Hive
- Règles Firestore strictes : un utilisateur = ses données uniquement
- Authentification obligatoire pour tous les écrans (sauf login)
- **Pass Santé QR** : jamais stocké dans Firestore, strictement local
- Statut VIH : jamais dans les notifications push visibles
- Conformité Loi camerounaise n° 2010/012

## Pass Santé QR — Spécificités

La feature `pass_sante/` est la seule à ne pas avoir de datasource réseau.

Son repository implémenté lit et écrit exclusivement dans Hive.

Aucune donnée du Pass Santé ne transite par Firestore.

### Données encodées dans le QR Code

Page HTML autonome minifiée encodée en Base64 (Data URL).

Contient :
- Bloc identité (nom, date naissance, sexe)
- Bloc urgence (groupe sanguin, allergies, traitements)
- Bloc médical (pathologies chroniques, dernier triage)
- Bloc contact d'urgence

### Formats de sortie

1. **Affichage in-app** : `PassSantePage` avec luminosité maximale
2. **Export autocollant** : PNG 400×400px pour impression
3. **Export carte** : PDF 85.6×54mm (format carte de crédit)

## Internationalisation

5 langues supportées :
- Français (`fr`) — langue principale
- Anglais (`en`)
- Fulfuldé (`ful`)
- Pidgin English (`pcm`)
- Ewondo/Beti (`ewo`)

## Tests

Couverture minimale : **80%**

Structure :
- `test/unit/` — Tests unitaires des UseCases
- `test/bloc/` — Tests BLoC (via `bloc_test`)
- `test/widget/` — Tests widget des composants core

Utilisation de `mocktail` pour les mocks.

## Performance Cible

- Cold start Android : < 2 secondes (Tecno Spark)
- Taille APK release : < 30 MB (`--split-per-abi`)
- Aucun jank sur les listes (`ListView.builder`)
- Images : `cached_network_image` avec placeholder shimmer

## CI/CD

Pipeline GitHub Actions :
1. `dart format --set-exit-if-changed .`
2. `flutter analyze --fatal-infos`
3. `flutter test --coverage`
4. Vérification coverage > 80%
5. `flutter build apk --release --obfuscate --split-debug-info=debug_info/ --split-per-abi`
6. Upload APK en artifact

## Packages Clés

| Usage | Package |
|-------|---------|
| State Management | `flutter_bloc`, `equatable` |
| DI | `get_it`, `injectable` |
| Navigation | `go_router` |
| HTTP | `dio` |
| Supabase | `supabase_flutter` |
| Carte | `flutter_map`, `latlong2` |
| Géoloc | `geolocator`, `geocoding` |
| IA | `google_generative_ai` |
| QR Code | `qr_flutter`, `printing` |
| Stockage | `hive_flutter`, `flutter_secure_storage` |
| Tests | `bloc_test`, `mocktail` |

---

**Date de création** : 2024
**Version** : 1.0.0
**Auteur** : VitaLink Team
