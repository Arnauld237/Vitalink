# VitaLink — Master Prompt Final de Développement
## Version 2.0 — Fusion optimisée (Prompt original + apports Gemini)

> **À lire en entier avant d'écrire la première ligne de code.**
> Ce document est le cahier des charges technique et fonctionnel complet de VitaLink. Il s'adresse à tout agent IA de codage opérant sur **Google Antigravity**, **Project IDX**, **Cursor** ou tout IDE agentique 2025-2026. Chaque section doit être respectée dans l'ordre indiqué.
>
> **Si tu utilises Cursor :** indexe le projet avec `@Codebase` après la structure initiale pour maintenir une vision globale du code. Lance des agents parallèles — un pour le backend Firebase/Supabase, un pour le frontend — dès le Sprint 2.

---

## 0. Contexte et positionnement du projet

VitaLink est une **Progressive Web App (PWA) + Application Flutter** d'assistance et de suivi médical assistée par intelligence artificielle, conçue pour les populations camerounaises. Le choix d'une PWA garantit l'accès depuis tout navigateur mobile sans passer par les stores, avec une expérience native sur Android et iOS. Une version Flutter native est prévue en V2 pour les fonctions nécessitant un accès matériel avancé (Bluetooth, NFC).

**Problèmes adressés :** déserts médicaux, abandon thérapeutique, automédication dangereuse, accès tardif aux urgences, méconnaissance des structures sanitaires, barrières linguistiques.

**Profil épidémiologique prioritaire à ancrer dans toute l'IA :** paludisme, VIH/SIDA, tuberculose, choléra, hypertension artérielle, diabète de type 2. Ces pathologies doivent figurer dans chaque System Prompt envoyé aux modèles d'IA.

**10 modules fonctionnels :**

1. Profil médical numérique (`MedicalRecord`)
2. Triage intelligent par IA (pathologies locales prioritaires)
3. Suivi des maladies chroniques
4. Téléconsultation IA + médecin
5. Bouton SOS + appel au 119 + `triggerEmergency()`
6. Carte géolocalisée des services de santé (`HealthProvider`)
7. Prévention et alertes épidémiques
8. Plan de soins et ordonnance numérique
9. Tableau de bord de santé publique
10. **Pass Santé Physique — QR Code d'urgence**

---

## 1. Environnement de développement et IDE

### IDE principal — Google Antigravity (ou Cursor / Project IDX)

**Google Antigravity** est l'IDE de référence pour ce projet. Sa capacité à lancer **plusieurs agents en parallèle** est essentielle : un agent code le backend Firebase/Supabase pendant qu'un autre construit le frontend React/Flutter simultanément. Cela divise par deux le temps de développement des sprints critiques.

- **Si Cursor :** utiliser `@Codebase` après la structure initiale pour indexer tout le projet. Utiliser `@Docs` pour référencer la documentation Flutter/Next.js directement dans les prompts agents.
- **Si Project IDX :** configurer `.idx/dev.nix` pour inclure Flutter, Dart, Node.js 20, Google Cloud SDK, JDK 17.

### Stack technique — deux cibles

#### Cible principale : Progressive Web App (Next.js)

| Couche | Technologie | Justification |
|---|---|---|
| **Framework** | Next.js 14+ (App Router) | SSR, SSG, API Routes, excellent SEO, déploiement Firebase Hosting |
| **Langage** | TypeScript strict (`strict: true`) | Typage fort, zéro `any`, inférence Zod automatique |
| **Styling** | Tailwind CSS 3+ | Mobile-first, dark mode natif, bundle réduit |
| **Composants UI** | shadcn/ui (Radix UI) | Accessibles, customisables, compatibles dark mode |
| **State management** | Zustand + TanStack Query v5 | Zustand pour état global, TanStack pour données serveur |
| **Formulaires** | React Hook Form + Zod | Validation robuste avec typage automatique |
| **Animations** | Framer Motion | Micro-interactions, gestes tactiles, transitions de pages |
| **Icônes** | Lucide React | Cohérent, léger, open source |
| **Design DNA** | Stitch MCP (`VitaLink_V1`) | Récupère automatiquement couleurs, composants et layouts depuis Stitch |

#### Cible secondaire V2 : Flutter (Clean Architecture + BLoC)

Appliquer la **Clean Architecture** avec séparation Domain / Data / Presentation. Utiliser **BLoC** comme gestionnaire d'état principal (alternative : Provider pour les modules moins complexes). Principe de **composition** obligatoire — jamais d'héritage profond.

---

## 2. Workflow Design — Stitch MCP (étape obligatoire avant tout code UI)

**Avant d'écrire le moindre composant UI**, récupérer le Design DNA depuis Stitch via le protocole MCP :

1. Connecter l'agent au projet Stitch `VitaLink_V1` via MCP
2. Extraire automatiquement : palette de couleurs, typographie, composants atomiques, grilles de layout, variantes dark/light
3. Générer les tokens Tailwind / ThemeData Flutter correspondants
4. Générer les widgets/composants de base (boutons, cards, badges, inputs) en respectant scrupuleusement le **design atomique défini dans Stitch**

### Thème visuel imposé : **High-Tech Medical Dark**

- **Mode sombre par défaut** — priorité absolue pour la lisibilité en conditions lumineuses difficiles (plein soleil tropical, écrans basse qualité des appareils d'entrée de gamme)
- Boutons SOS à contraste maximal (blanc sur rouge vif) — lisibles même avec vision réduite
- Configurer `darkMode: 'class'` dans Tailwind — utiliser `next-themes` pour la gestion du thème
- Chaque composant doit avoir ses variantes `dark:` définies
- Ne jamais hardcoder une couleur sans sa contrepartie dark

### Palette de couleurs VitaLink (tokens Tailwind custom)

Définir dans `tailwind.config.ts` sous `theme.extend.colors` :

- **`vl-red`** `#A32D2D` — urgences, bouton SOS, alertes critiques
- **`vl-blue`** `#185FA5` — navigation, liens, informations
- **`vl-teal`** `#0F6E56` — pharmacies, succès, confirmations
- **`vl-purple`** `#534AB7` — modules IA, fonctions actives
- **`vl-amber`** `#BA7517` — avertissements, niveaux modérés
- **`vl-gray`** `#5F5E5A` — textes secondaires
- **`vl-bg`** `#0D0D0D` (dark) / `#F5F5F0` (light) — arrière-plan général

Définir les variantes `50` (clair) et `900` (foncé) pour chaque couleur principale.

### Typographie

- Police principale : **Nunito** (Google Fonts) — excellente lisibilité mobile, adaptée aux utilisateurs peu alphabétisés
- Importer via `next/font/google` dans `app/layout.tsx` (Next.js) ou via `google_fonts` (Flutter)
- Taille minimale absolue : 12sp / 12px — accessibilité écrans basse résolution

---

## 3. Modèles de données fondateurs (à créer en premier, avant tout UI)

L'agent doit commencer par structurer les modèles de données suivants avant toute interface. Ils sont les fondations de toute l'architecture.

### `User` — Identité et authentification

```
id: string (UUID Firebase/Supabase)
email: string
telephone: string
role: "patient" | "agent_sante" | "admin"
langue: "fr" | "en" | "ful" | "pcm" | "ewondo"
dateCreation: timestamp
dernierAcces: timestamp
```

### `MedicalRecord` — Dossier médical chiffré

```
patientId: string (ref User)
prenom: string
nom: string
dateNaissance: date
sexe: "M" | "F"
groupeSanguin: "A+" | "A-" | "B+" | "B-" | "AB+" | "AB-" | "O+" | "O-"
allergies: string[]
traitements: { nom: string; dose: string; frequence: string; duree: string }[]
antecedents: string[]
pathologiesChroniques: string[]
contactUrgence: { nom: string; telephone: string; relation: string }
medecinRef: { nom: string; telephone: string; structure: string }
derniertriage: { date: timestamp; niveau: "Bénin" | "Modéré" | "Urgent"; resume: string }
passQRCodeHash: string (hash local — jamais stocké en base)
```

### `HealthProvider` — Structure sanitaire géolocalisée

```
id: string
nom: string
type: "hôpital" | "dispensaire" | "pharmacie" | "centre_specialise" | "laboratoire" | "vaccination"
coordonnees: { lat: number; lng: number } (GeoPoint Firestore)
geohash: string (pour requêtes géospatiales)
adresse: string
telephone: string
horaires: { ouverture: string; fermeture: string; joursOuverts: string[] }
gardeNuit: boolean
servicesDisponibles: string[]
medicamentsDisponibles: string[] (pharmacies uniquement)
misAJourLe: timestamp
```

### `TriageResult` — Résultat de triage IA

```
id: string
patientId: string
date: timestamp
symptomesDecrits: string
niveau: "Bénin" | "Modéré" | "Urgent"
resume: string
conseilsImmédiats: string[]
facteursRisque: string[]
modelUtilise: "gemini-1.5-flash" | "deepseek-r1" | "local-tree"
langueReponse: string
```

### `SOSAlert` — Alerte SOS communautaire

```
id: string (UUID)
patientId: string (ref User)
patientPrenom: string             — Prénom uniquement (confidentialité)
patientGroupeSanguin: string
patientAllergies: string[]
patientTraitements: string[]      — Médicaments actifs uniquement
position: { lat: number; lng: number }
geohash: string                   — Pour requêtes géospatiales Firestore
rayon: 50 | 100                   — Rayon d'alerte en mètres
statut: "actif" | "pris_en_charge" | "annulé" | "résolu"
declencheA: timestamp
prisEnChargeA: timestamp | null
repondants: string[]              — userIds ayant accepté d'intervenir
passQRCodeData: string            — HTML Base64 du Pass Santé (purger à résolution)
```

### `UserPresence` — Présence géolocalisée temps réel

```
userId: string
position: { lat: number; lng: number }
geohash: string
derniereMAJ: timestamp            — TTL : purger si > 5 minutes
estDisponible: boolean            — Peut recevoir des alertes SOS
roleSante: "patient" | "agent_sante" | "medecin" | "secouriste"
```

---

## 4. Services API — Tier 100% gratuit

### Règle impérative

Aucune API payante. Toutes les clés dans `.env.local` (Next.js) ou `.env` (Flutter), validées au démarrage via `@t3-oss/env-nextjs` + Zod — le build échoue si une clé manque. Jamais de clé en clair dans le code source.

### Tableau des services 2026

| Usage | Service principal | Alternative | Limite gratuite | Côté |
|---|---|---|---|---|
| **Tuiles cartographiques** | OpenStreetMap (Leaflet/flutter_map) | Google Maps Demo Key (prototypage) | Illimité (OSM) | Client |
| **Géocodage** | Nominatim (OSM) | Google Geocoding Demo Key | 1 req/sec illimité | Client |
| **IA Triage (raisonnement)** | **DeepSeek-R1** (open source) | Gemini 1.5 Flash | DeepSeek : illimité API publique | Serveur |
| **IA Triage (rapidité)** | Gemini 1.5 Flash | Gemini Nano (on-device) | 1 500 req/jour | Client/Serveur |
| **IA Médicale avancée** | Med-PaLM 2 / Gemini Flash 3 | DeepSeek-R1-Medical | Quota gratuit AI Studio | Serveur |
| **Auth + BDD principale** | Firebase (Spark plan) | **Supabase (Free Tier)** | Firebase : 50k lect/jour | Client + Serveur |
| **Notifications push** | Firebase Cloud Messaging | Supabase Realtime | Illimité | Client + Serveur |
| **Synthèse vocale** | Web Speech API (natif) | Google Cloud TTS (1M chars/mois) | Illimité (navigateur) | Client |
| **SMS d'alerte SOS** | Africa's Talking | Twilio (10$ crédits gratuits) | Sandbox gratuit | Serveur uniquement |
| **Analytics** | Firebase Analytics | Plausible (auto-hébergé) | Illimité | Client |
| **Crash reporting** | Sentry (5 000 erreurs/mois) | Firebase Crashlytics | Illimité | Client + Serveur |
| **Calcul d'itinéraires** | OSRM (instance publique) | GraphHopper (500 req/j) | Illimité OSRM | Client |
| **Stockage fichiers** | Firebase Storage (5 GB) | Supabase Storage (1 GB) | Selon plan | Client + Serveur |

### Stratégie double LLM — DeepSeek-R1 + Gemini Flash

Implémenter un système de routing IA avec deux modèles complémentaires :

- **DeepSeek-R1** : appels qui nécessitent un **raisonnement clinique approfondi** — diagnostic différentiel complexe, interprétation des antécédents, détection de clusters épidémiques. Modèle open-source, hébergeable localement pour zéro latence.
- **Gemini 1.5 Flash** : appels **rapides et multilingues** — triage rapide, suggestions immédiates, traduction en temps réel en fulfuldé/pidgin, génération de résumés de consultation.
- **Fallback local** : arbre de décision JSON embarqué pour le triage hors-ligne (les 5 pathologies les plus fréquentes au Cameroun).

### Utilisation de Google Maps Demo Key (phase de prototypage uniquement)

Pour accélérer le prototypage et bénéficier des données réelles de lieux (noms d'hôpitaux, pharmacies, cliniques), utiliser la **Google Maps Demo Key** en phase de développement. Elle ne nécessite pas de carte bancaire. Règles d'utilisation :

- Limitation : 100 requêtes/heure en mode démo
- Fonctions disponibles : Maps JavaScript API, Places API (nearby search), Directions API
- Remplacer par OpenStreetMap + Nominatim avant la mise en production
- Annoter chaque usage avec le commentaire `// TODO: remplacer par OSM en prod`

### Variables d'environnement (à documenter dans README.md)

```bash
# === PUBLIQUES (NEXT_PUBLIC_ / accessibles client) ===
NEXT_PUBLIC_FIREBASE_API_KEY=
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=
NEXT_PUBLIC_FIREBASE_PROJECT_ID=
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=
NEXT_PUBLIC_FIREBASE_APP_ID=
NEXT_PUBLIC_GEMINI_API_KEY=
NEXT_PUBLIC_MAPS_DEMO_KEY=           # Google Maps Demo Key — prototypage uniquement

# === SERVEUR UNIQUEMENT (jamais exposées au client) ===
FIREBASE_ADMIN_PRIVATE_KEY=
FIREBASE_ADMIN_CLIENT_EMAIL=
DEEPSEEK_API_KEY=                    # DeepSeek-R1 API
AT_API_KEY=                          # Africa's Talking
AT_USERNAME=
GOOGLE_TTS_API_KEY=
SUPABASE_URL=                        # Si alternative Supabase activée
SUPABASE_SERVICE_ROLE_KEY=
```

---

## 5. Architecture — Feature-Sliced Design (Next.js) / Clean Architecture (Flutter)

### Principe fondamental commun aux deux cibles

- **Composition obligatoire** — jamais d'héritage profond. Chaque fonctionnalité est une fonction ou un composant composable.
- **Séparation stricte Domain / Data / Presentation** — la logique métier ne connaît pas l'interface, l'interface ne connaît pas la source de données.
- **Aucune logique métier dans les widgets/composants UI** — ils émettent des événements et consomment des états.
- **Typage strict** — TypeScript `strict: true` (web) / Dart null safety (Flutter). Zéro `any`, zéro `dynamic` non justifié.

### Structure Next.js (App Router)

```
src/
├── app/
│   ├── (auth)/login/ et register/
│   ├── (dashboard)/
│   │   ├── layout.tsx            — Shell avec bottom nav + FAB SOS
│   │   ├── page.tsx              — Accueil
│   │   ├── triage/
│   │   ├── sos/
│   │   ├── carte/
│   │   ├── suivi/
│   │   ├── teleconsultation/
│   │   ├── prevention/
│   │   ├── plan-soins/
│   │   ├── dashboard/
│   │   └── pass-sante/
│   └── api/                      — API Routes (côté serveur uniquement)
│       ├── triage/               — Appels DeepSeek-R1 / Gemini
│       ├── sos/                  — SMS Africa's Talking
│       └── structures/           — Requêtes Firestore géospatiales
├── components/
│   ├── ui/                       — Composants shadcn/ui
│   └── core/                     — Composants VitaLink réutilisables
├── lib/
│   ├── models/                   — Types TS : User, MedicalRecord, HealthProvider, TriageResult
│   ├── stores/                   — Stores Zustand
│   ├── hooks/                    — Custom hooks (useTriageAI, useSpeech, useOnlineStatus)
│   ├── ai/                       — Clients DeepSeek + Gemini avec routing
│   └── validations/              — Schémas Zod
└── middleware.ts                  — Auth Firebase + vérification rôles
```

### Structure Flutter V2 (Clean Architecture)

```
lib/
├── core/
│   ├── constants/                — Couleurs, routes, endpoints, System Prompts IA
│   ├── errors/                   — Failures typés (NetworkFailure, SOSFailure, AIFailure...)
│   ├── usecases/                 — UseCase abstrait générique
│   └── di/                       — GetIt + injectable
├── features/
│   ├── auth/ triage/ sos/ carte/ suivi/ teleconsultation/
│   ├── prevention/ plan_soins/ dashboard/ pass_sante/
│   └── [chaque feature] :
│       ├── domain/entities/ + repositories/ + usecases/
│       ├── data/models/ + datasources/ + repositories/
│       └── presentation/bloc/ + pages/ + widgets/
└── l10n/                         — app_fr.arb, app_en.arb, app_ful.arb, app_pcm.arb, app_ewondo.arb
```

---

## 6. Implémentation des modules

### Ordre de création — règle absolue

**Next.js :** types Zod → hooks → store Zustand → API Route ou Server Action → composants → page → tests

**Flutter :** entité domain → repository abstrait → usecase → test usecase → modèle data → datasource → repository impl → BLoC → test BLoC → page → widgets

Ne jamais créer la page avant que les types/tests soient définis.

---

### Module 2 — Triage Intelligent IA

#### System Prompt à injecter dans CHAQUE appel LLM (ancrer le contexte camerounais)

```
Tu es un assistant de triage médical pour VitaLink, opérant dans le contexte
sanitaire camerounais. CONTEXTE ÉPIDÉMIOLOGIQUE PRIORITAIRE : paludisme (35% des
consultations), VIH/SIDA (prévalence 3,4%), tuberculose, choléra, hypertension
artérielle et diabète de type 2.

RÈGLES IMPÉRATIVES :
- Tu NE poses JAMAIS de diagnostic médical définitif.
- Tu ORIENTES uniquement : Bénin | Modéré | Urgent.
- En cas de doute, classer TOUJOURS Urgent.
- Prioriser systématiquement les pathologies locales dans ton évaluation.
- Prendre en compte le profil patient injecté (âge, sexe, antécédents, traitements).
- Terminer CHAQUE réponse par la recommandation de consulter un professionnel de santé.
- Répondre en JSON strict : { niveau, resume, conseils_immediats, facteurs_risque, langue_reponse }
```

#### Routing IA dual model

- **DeepSeek-R1** → cas complexes (symptômes multiples, antécédents lourds, grossesse)
- **Gemini 1.5 Flash** → cas simples, réponses rapides, saisie vocale en langues locales
- **Fallback local** → JSON offline avec les 5 pathologies les plus fréquentes si zéro réseau

#### Modes de saisie

- Texte libre multilingue (français, anglais, fulfuldé, pidgin, ewondo)
- Dictée vocale via Web Speech API avec détection automatique de la langue
- Questionnaire guidé par pictogrammes (accessibilité populations peu alphabétisées)
- Mode USSD simplifié : sélection de symptômes par boutons larges, arbre de décision local

---

### Module 5 — Bouton SOS Communautaire et `triggerEmergency()`

Ce module est **la priorité critique absolue**. Il doit fonctionner même sans internet. Tester impérativement en mode avion ET sur réseau 2G simulé (200 Kbps) avant toute release.

#### Philosophie du nouveau SOS — Pourquoi un modèle communautaire

Le système de secours étatique camerounais (119) souffre de délais d'intervention élevés et d'une couverture géographique insuffisante. Le bouton SOS VitaLink ne s'appuie donc **pas** sur un appel à une centrale d'urgence. Il repose sur un **modèle de premier secours communautaire** : alerter tous les utilisateurs VitaLink présents dans un rayon de 50 à 100 mètres autour du lanceur d'alerte, qui deviennent les premiers intervenants potentiels. Ce modèle s'inspire des systèmes **First Responder** qui ont démontré leur efficacité dans les contextes à faible densité de secours professionnels.

La communauté de proximité est le premier SAMU disponible.

#### Modèle de données — `SOSAlert`

```
id: string (UUID)
patientId: string (ref User)
patientNom: string
patientGroupeSanguin: string
patientAllergies: string[]
patientTraitements: string[]
position: { lat: number; lng: number }
geohash: string                       — Pour les requêtes de proximité Firestore
rayon: 50 | 100                       — Rayon d'alerte en mètres
statut: "actif" | "pris_en_charge" | "annulé" | "résolu"
declencheA: timestamp
prisEnChargeA: timestamp | null
prisEnChargePar: string | null        — userId du répondant
repondants: string[]                  — Liste des userIds ayant accepté d'intervenir
qrCodeData: string                    — HTML encodé Base64 du Pass Santé (jamais Firestore en prod)
```

#### Modèle de données — `UserPresence`

```
userId: string
position: { lat: number; lng: number }
geohash: string
derniereMAJ: timestamp                — TTL : 5 minutes, purger si > 5 min
estDisponible: boolean                — L'utilisateur peut recevoir des alertes SOS
roleSante: "patient" | "agent_sante" | "medecin" | "secouriste"
```

#### Fonction `triggerEmergency()` — Séquence complète

Déclencher dans cet ordre précis (T=0 à T=60 secondes) :

- **T=0** — Appui maintenu 3 secondes avec animation SVG `stroke-dasharray` de progression + vibration haptique `navigator.vibrate([200, 100, 200, 100, 200])`. Affichage du compte à rebours visuel.

- **T=3s** — Récupération GPS via `navigator.geolocation.getCurrentPosition()` (timeout 10s, fallback dernière position connue dans IndexedDB). Calcul du geohash de la position.

- **T=3s simultané** — Écriture de l'alerte `SOSAlert` dans Firestore avec `statut: "actif"` et position GPS. Cette écriture déclenche automatiquement les Firestore Real-time Listeners des utilisateurs proches.

- **T=4s** — Requête Firestore géospatiale : récupérer tous les documents `UserPresence` dont le geohash correspond au rayon de 50m (priorité 1) puis 100m (priorité 2) autour de la position du patient. Trier par distance réelle calculée côté client.

- **T=4s simultané** — Envoi de notifications push FCM ciblées aux utilisateurs de la zone via l'API Route `/api/sos/notify` (côté serveur) :
  - Notification prioritaire (rayon 50m) : `"🚨 URGENCE MÉDICALE à 45m — Amina a besoin d'aide. Tapez pour intervenir."`
  - Notification secondaire (rayon 100m) : `"⚠️ Alerte médicale à 80m — Un utilisateur VitaLink a besoin de secours."`
  - La notification affiche le prénom du patient, la distance estimée, et deux boutons d'action : **J'arrive** et **Pas disponible**

- **T=5s** — Affichage automatique du `PassSanteWidget` en plein écran sur le téléphone du patient (modal `fixed inset-0 z-50`) pour les personnes physiquement présentes qui peuvent scanner le QR Code.

- **T=5s simultané** — Mise à jour en temps réel de la position du patient dans Firestore toutes les 30 secondes tant que l'alerte est `"actif"`.

- **T=60s (fallback)** — Si aucun utilisateur n'a répondu `"J'arrive"` en 60 secondes : envoi automatique d'un SMS au contact d'urgence désigné via Africa's Talking avec les coordonnées GPS et un lien vers la position live. Format SMS compact (160 caractères max) :
  ```
  VITALINK URGENCE: Amina Mbarga a besoin d'aide. GPS: 3.8667,11.5167
  GS:O+ ALLERGIE:Pénicilline. Aucun secours proche disponible.
  ```

#### Comportement côté répondant (utilisateur proche qui reçoit l'alerte)

Quand un utilisateur proche reçoit la notification push FCM :
- L'application s'ouvre sur un écran `AlerteSOS` dédié affichant : nom du patient (prénom uniquement), distance estimée, groupe sanguin, allergies critiques, et une carte centrée sur la position du patient
- Deux actions disponibles : **J'arrive** (inscrit le répondant dans `repondants[]`, met `statut: "pris_en_charge"`, notifie le patient et les autres répondants) ou **Pas disponible** (ignoré)
- Si le répondant clique **J'arrive** : ouverture automatique de l'itinéraire vers la position du patient via OSRM (marche à pied prioritaire)
- Le répondant voit la position du patient **en temps réel** sur la carte, mise à jour toutes les 30 secondes
- Une fois sur place, le répondant peut scanner le QR Code Pass Santé du patient pour accéder à sa fiche médicale complète

#### Écran `AlerteSOS` pour les répondants — spécification UI

- Fond rouge vif (#A32D2D) pour capter l'attention immédiatement
- En-tête : "🚨 URGENCE MÉDICALE À [X]m"
- Carte miniature centrée sur la position du patient avec marker pulsant animé
- Card de données vitales : prénom, groupe sanguin (grande taille), allergies (fond rouge)
- Bouton vert "✓ J'arrive — voir l'itinéraire" (pleine largeur, hauteur 56px minimum)
- Bouton gris "Pas disponible" (secondaire, discret)
- Compteur des répondants en chemin : "2 personnes arrivent déjà"
- Si un médecin ou agent de santé répond : badge "👨‍⚕️ Professionnel de santé en route" affiché sur l'écran du patient

#### Position live du patient sur la carte des répondants

Sur la carte principale `CarteSantePage`, en cas d'alerte SOS active dans la zone :
- Marker SOS pulsant rouge animé apparaît automatiquement sur la carte de **tous** les utilisateurs proches (Firestore Real-time Listener)
- Marker disparaît automatiquement quand `statut` passe à `"résolu"` ou `"annulé"`
- Rayon de 50m et 100m visibles autour du marker SOS
- L'utilisateur peut taper sur le marker pour voir la fiche résumée et décider d'intervenir

#### Annulation et résolution de l'alerte

- Le patient peut annuler l'alerte à tout moment depuis l'écran SOS actif : met `statut: "annulé"`, envoie une notification de désescalade à tous les répondants ("La personne est hors de danger")
- Un répondant sur place peut marquer l'alerte `"résolu"` après avoir pris en charge le patient
- Timeout automatique : si l'alerte reste `"actif"` plus de 30 minutes sans mise à jour de position, passer à `"résolu"` automatiquement (Cloud Function Firebase)

#### Comportement hors-ligne

- Si le patient est hors-ligne au déclenchement : conserver l'alerte dans IndexedDB + Background Sync. Dès que le réseau est restauré, publier immédiatement dans Firestore.
- L'appel vocal au contact d'urgence (`tel:` natif GSM) reste disponible comme fallback hors-ligne via un bouton secondaire "Appeler mon contact d'urgence" visible sur l'écran SOS.
- Le QR Code Pass Santé est toujours disponible hors-ligne (IndexedDB).

#### Confidentialité et consentement dans le SOS communautaire

- Au premier lancement de l'application, afficher une modale de consentement expliquant que la position GPS sera partagée avec des inconnus proches en cas d'urgence. L'utilisateur doit accepter explicitement.
- Seul le prénom (jamais le nom complet) est affiché aux répondants non vérifiés
- Le groupe sanguin et les allergies sont affichés — mais jamais les pathologies chroniques complètes ni le statut VIH
- Les données de position GPS sont purgées de Firestore dès que l'alerte est résolue (Cloud Function triggered)
- Un utilisateur peut désactiver sa disponibilité comme répondant depuis les paramètres ("Ne pas recevoir les alertes SOS proches")

---

### Module 6 — Carte Géolocalisée

#### Phase prototypage (Google Maps Demo Key)

```javascript
// PROTOTYPAGE UNIQUEMENT — remplacer par OSM avant production
// TODO: remplacer par OpenStreetMap + Nominatim en prod
const map = new google.maps.Map(element, {
  center: { lat: 3.8667, lng: 11.5167 }, // Yaoundé
  zoom: 13,
});
// Nearby Search pour hôpitaux, pharmacies, dispensaires
```

#### Phase production (OpenStreetMap + Leaflet)

Utiliser `react-leaflet` avec tuiles `https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png`. Importer dynamiquement avec `next/dynamic` et `{ ssr: false }`. Géocodage inverse via Nominatim (respecter User-Agent et 1 req/sec).

**Fonctionnalités :**
- Markers SVG custom par type (H=hôpital rouge, D=dispensaire bleu, Rx=pharmacie verte)
- Clustering `react-leaflet-cluster`
- Cercles de rayon 500m et 2km autour de l'utilisateur
- Popup avec bouton `tel:` direct et itinéraire OSRM
- Cache des tuiles offline via Service Worker (stratégie Stale While Revalidate)
- **Markers SOS temps réel** : afficher un marker rouge pulsant animé pour toute alerte `SOSAlert` active dans la zone visible de la carte. Firestore Real-time Listener sur la collection `sos_alerts` filtré par geohash. Le marker disparaît automatiquement dès que le statut passe à `"résolu"` ou `"annulé"`. Taper sur le marker ouvre l'écran `AlerteSOS` avec la fiche du patient et les boutons d'action.
- **Rayon SOS visible** : cercle rouge semi-transparent de 50m et 100m autour du marker SOS actif

---

### Module 10 — Pass Santé QR Code

**Principe :** QR Code encodant une Data URL `data:text/html;base64,...` — page HTML autonome lisible sans app, sans internet, sans serveur. Niveau de correction d'erreur **H** (30% de redondance) obligatoire pour résister à une carte physique abîmée.

**Contenu compressé encodé :** groupe sanguin en grand, allergies en rouge vif, traitements actifs, contact d'urgence, pathologies chroniques. Jamais le statut VIH — uniquement les médicaments antirétroviraux sous nom générique.

**Formats de sortie :** affichage in-app plein écran (luminosité forcée à 100%), export PNG autocollant 5×5cm, export PDF carte de crédit (85,6×54mm) pour plastification.

**Stockage :** IndexedDB uniquement — jamais Firestore. Zéro transmission réseau.

**Intégration SOS :** s'affiche automatiquement en overlay au déclenchement de `triggerEmergency()`.

---

### Modules 3, 4, 7, 8, 9 — Spécifications synthétiques

**Module 3 (Suivi chronique) :** rappels via Web Notifications API + Service Worker, graphiques `recharts`, synchronisation différée Hive/IndexedDB → Firestore. Pathologies : VIH, diabète, HTA, tuberculose (suivi DOT), paludisme récurrent, asthme.

**Module 4 (Téléconsultation) :** Jitsi Meet iframe API (open source, gratuit, illimité). Résumé IA pré-rempli par DeepSeek-R1 avant connexion. Ordonnance PDF via `@react-pdf/renderer`. Partage via Web Share API.

**Module 7 (Prévention) :** algorithme de détection clusters — si >10 cas similaires dans 5km en <48h, alerte FCM aux agents de santé de la zone. Calendrier vaccinal EPI Cameroun intégré. Alertes saisonnières (paludisme saison des pluies, méningite saison sèche).

**Module 8 (Plan de soins) :** PDF structuré `@react-pdf/renderer` — motif, résumé IA, médicaments avec posologie, conseils, prochain RDV, signaux d'alarme. Partage WhatsApp/SMS.

**Module 9 (Dashboard) :** réservé rôles `admin` + `agent_sante`. Vérification rôle dans `middleware.ts` via Firebase custom claims. Graphiques `recharts`. Export CSV via `papaparse`.

---

## 7. Stratégie hors-ligne — PWA Offline-First

### Stratégies Service Worker

| Ressource | Stratégie |
|---|---|
| Assets statiques (JS, CSS, fonts) | Cache First |
| Pages Next.js | Network First + fallback cache |
| Tuiles OSM | Stale While Revalidate |
| API Routes | Network First + fallback IndexedDB |
| Requêtes SOS `/api/sos` | **Background Sync Queue** — ne jamais perdre une alerte |

### Données offline garanties (IndexedDB)

- `MedicalRecord` complet — profil patient chiffré
- Contacts d'urgence
- Dernier `TriageResult`
- QR Code Pass Santé (Blob — jamais Firestore)
- Rappels médicaments planifiés
- Ordonnances PDF en cache
- Tuiles carte préchargées sur la zone de l'utilisateur

### Données en synchronisation différée

- Journal des prises de médicaments (Hive/IndexedDB → Firestore)
- Mesures biométriques (glycémie, tension, etc.)
- SMS SOS non envoyés (Background Sync)

### Indicateur réseau

Composant `EtatConnexion` fixé en haut, basé sur `navigator.onLine` + events `online/offline`. Désactiver les fonctions réseau-only avec `opacity-50 cursor-not-allowed` + tooltip. Ne jamais laisser une fonction hors-ligne échouer silencieusement.

---

## 8. Internationalisation — 5 langues

Utiliser `next-intl` (Next.js) ou les fichiers `.arb` (Flutter) :

- `fr.json` / `app_fr.arb` — Français (langue par défaut)
- `en.json` / `app_en.arb` — Anglais
- `ful.json` / `app_ful.arb` — Fulfuldé (Nord Cameroun, 7M+ locuteurs)
- `pcm.json` / `app_pcm.arb` — Pidgin English (Cameroun anglophone)
- `ewondo.json` / `app_ewondo.arb` — Ewondo/Beti (Centre et Sud)

Zéro string littérale dans les composants. Choix de langue persisté dans Firestore + cookie `NEXT_LOCALE`.

---

## 9. Standards de qualité

### Conventions de nommage

- Composants React : PascalCase (`BoutonSOS.tsx`, `PassSanteWidget.tsx`)
- Hooks : camelCase + préfixe `use` (`useTriageAI.ts`, `useTriggerEmergency.ts`)
- Stores : camelCase + suffixe `Store` (`usePatientStore.ts`, `useMedicalRecordStore.ts`)
- API Routes : kebab-case (`/api/sos`, `/api/triage`)
- Modèles de données : PascalCase (`MedicalRecord`, `HealthProvider`, `TriageResult`)
- Commentaires et JSDoc : en **français** pour toute logique métier complexe

### TypeScript strict

- `strict: true` dans `tsconfig.json` — aucune exception
- Zéro `any` — remplacer par `unknown` + type guards
- Tous les modèles validés par Zod, inférés via `z.infer<>`
- Zéro `// @ts-ignore` sans commentaire explicatif justifié

### Tests — couverture minimale

- Coverage global : **80% minimum** — vérifiée en CI (build échoue si inférieur)
- Tests unitaires Vitest pour tous les hooks custom et fonctions IA (`useTriageAI`, `triggerEmergency`)
- Tests composants avec Testing Library pour les composants `core/`
- Tests E2E Playwright : parcours SOS, triage, inscription — testés sur Chrome mobile simulé 375px
- Mock des appels IA avec MSW (Mock Service Worker) — ne jamais appeler les vrais LLM en tests

### Performance cible (Core Web Vitals)

- LCP < 2,5s sur connexion 3G
- INP < 200ms
- CLS < 0,1
- Bundle JS initial < 150 kB (gzippé) — auditer avec `@next/bundle-analyzer`
- Cold start Flutter < 2s sur Tecno Spark / Infinix Hot (appareils cibles Cameroun)

---

## 10. Sécurité et confidentialité

- Variables d'environnement validées via `@t3-oss/env-nextjs` + Zod — build échoue si clé manquante
- Clés serveur (Africa's Talking, Firebase Admin, DeepSeek) jamais exposées au client
- API Route `/api/sos` protégée par vérification token Firebase ID côté serveur
- Règles Firestore : un utilisateur ne lit/écrit que ses propres documents
- `middleware.ts` vérifie token + custom claim `role` sur toutes les routes protégées
- Headers HTTP sécurisés dans `next.config.ts` : CSP, X-Frame-Options, HSTS
- Statut VIH jamais dans les notifications push visibles sur écran verrouillé
- Conformité loi camerounaise n° 2010/012 sur la protection des données personnelles
- Chiffrement AES-256 des données médicales dans IndexedDB/Hive

### Rôles Firestore

- `patient` — lit/écrit ses propres données uniquement
- `agent_sante` — lit données anonymisées de sa zone géographique
- `admin` — accès complet au tableau de bord santé publique

---

## 11. CI/CD — GitHub Actions + Firebase Hosting

```yaml
# .github/workflows/vitalink-ci.yml
steps:
  1. npm run lint               # ESLint + Prettier — échec si warnings
  2. npm run type-check         # tsc --noEmit — échec si erreur TypeScript
  3. npm run test -- --coverage # Vitest — échec si coverage < 80%
  4. npx playwright test        # E2E — échec si parcours SOS ou triage échoue
  5. npm run build              # Build Next.js — échec si erreur
  6. npm run analyze            # Audit bundle — warning si > 150 kB initial
  7. firebase deploy --only hosting  # Déploiement auto Firebase Hosting
```

Pipeline sur chaque push et pull request. Aucun merge sur `main` sans pipeline vert. Previews automatiques par branche via Firebase Hosting Channels.

---

## 12. Roadmap — 6 sprints (agents parallèles recommandés à partir de S2)

| Sprint | Contenu | Critère de validation |
|---|---|---|
| **S1** | Setup + Core + Auth + Modèles données | Next.js configuré, PWA installable, `User` + `MedicalRecord` + `HealthProvider` définis avec Zod, Auth Firebase, profil Firestore, CI verte, Lighthouse PWA > 90 |
| **S2** | SOS Communautaire (M5) + Triage IA (M2) + Pass Santé QR (M10) | `triggerEmergency()` publie dans Firestore, FCM notifie les utilisateurs dans le rayon, écran `AlerteSOS` affiche la fiche patient, itinéraire OSRM ouvert au répondant, fallback SMS Africa's Talking après 60s sans réponse, test mode avion réussi, QR Code lisible offline |
| **S3** | Carte (M6) + Suivi chronique (M3) | Maps Demo Key en dev, migration OSM planifiée, Leaflet dynamique, markers SOS temps réel via Firestore listener, rappels Web Notifications push, graphiques recharts |
| **S4** | Téléconsultation (M4) + Prévention (M7) | Jitsi Meet intégré, ordonnance PDF téléchargeable, alertes FCM cluster épidémique reçues |
| **S5** | Plan de soins (M8) + Dashboard (M9) | PDF Web Share API, graphiques dashboard, export CSV, rôles vérifiés en middleware |
| **S6** | i18n 5 langues + Tests + Polish | Coverage > 80%, Core Web Vitals au vert sur 3G simulé, WCAG 2.1 AA passé, README.md avec diagramme architecture complet |

---

## 13. Fichiers à créer en premier — bootstrap (avant tout UI)

Dans cet ordre strict :

1. `README.md` — diagramme architecture, liste complète des variables d'environnement, instructions d'installation (générer avec l'agent dès S1)
2. `ARCHITECTURE.md` — décisions techniques documentées, justification du choix double LLM, justification du SOS communautaire vs 119
3. `src/lib/types/models.ts` — types TypeScript `User`, `MedicalRecord`, `HealthProvider`, `TriageResult`, `SOSAlert`, `UserPresence`
4. `src/lib/validations/schemas.ts` — schémas Zod pour chaque modèle dont `SOSAlertSchema` et `UserPresenceSchema`
5. `src/lib/env.ts` — validation `@t3-oss/env-nextjs` de toutes les variables
6. `tailwind.config.ts` — tokens VitaLink, dark mode, police Nunito
7. `src/lib/firebase/client.ts` — initialisation Firebase singleton côté client
8. `src/lib/firebase/admin.ts` — Firebase Admin (Server Actions uniquement)
9. `src/lib/ai/router.ts` — routing DeepSeek-R1 / Gemini Flash avec fallback local
10. `src/lib/ai/systemPrompts.ts` — System Prompts avec contexte épidémiologique camerounais
11. `src/lib/stores/patientStore.ts` — store Zustand `MedicalRecord` avec persistence IndexedDB
12. `src/lib/stores/connectivityStore.ts` — état réseau temps réel
13. `src/components/core/BoutonSOS.tsx` — avec hook `useTriggerEmergency` et animation
14. `src/app/(dashboard)/layout.tsx` — shell avec FAB SOS persistant
15. `middleware.ts` — auth + rôles Firebase
16. `public/manifest.json` — PWA manifest complet

> **Note Pass Santé QR :** la feature `pass-sante/` n'effectue aucun appel réseau. Elle lit et écrit exclusivement dans IndexedDB. Cette contrainte est documentée dans `ARCHITECTURE.md`.

---

## 14. Instructions finales pour l'agent de développement

- **Lire ce document en entier avant d'écrire la première ligne de code**
- **Commencer par les modèles de données** `User`, `MedicalRecord`, `HealthProvider` — aucun UI avant que les types soient définis et validés par Zod
- **Google Antigravity / Cursor :** lancer des agents parallèles dès S2 — un agent backend (Firebase/Supabase, API Routes, logique IA), un agent frontend (composants, pages, stores)
- **Cursor :** indexer le projet avec `@Codebase` après la structure initiale — maintenir une vision globale pour la portabilité du code
- Commenter en français (JSDoc) toute logique métier complexe
- Chaque commit au format conventionnel : `feat(sos): ajouter Background Sync pour alertes hors-ligne`
- Aucune feature "terminée" sans test unitaire ou composant correspondant
- **`triggerEmergency()` est la fonction la plus critique** — la tester en mode avion, réseau 2G simulé (200 Kbps), viewport 375px mobile, et batterie faible simulée
- Utiliser `next/dynamic` + `{ ssr: false }` pour tout composant accédant à `window`, `document`, `navigator`
- La Web Speech API n'est pas supportée sur tous les navigateurs — fallback texte obligatoire
- Tester en priorité sur Chrome Android simulé (Pixel 5, 375px) et Safari iOS — les deux navigateurs majoritaires au Cameroun
- La lisibilité du code, l'accessibilité (WCAG 2.1 AA) et la résilience hors-ligne priment sur toute optimisation prématurée