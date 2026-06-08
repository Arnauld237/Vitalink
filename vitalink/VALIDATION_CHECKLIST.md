# ✅ Checklist de Validation - Gemini Integration

## Avant de commencer
- [ ] Node.js / Dart SDK 3.4+ installé (`dart --version`)
- [ ] Flutter 3.22+ installé (`flutter --version`)
- [ ] Compte Google créé
- [ ] Accès à Internet

## Configuration initiale
- [ ] Obtenir clé Gemini sur https://aistudio.google.com
- [ ] Créer `.env` depuis `.env.example` (`cp .env.example .env`)
- [ ] Ajouter `GEMINI_API_KEY=...` dans `.env`
- [ ] Ajouter `SUPABASE_URL=...` dans `.env`
- [ ] Ajouter `SUPABASE_ANON_KEY=...` dans `.env`

## Build et dépendances
- [ ] Exécuter `flutter pub get`
- [ ] Exécuter `dart run build_runner build --delete-conflicting-outputs`
- [ ] Vérifier que `lib/core/config/env.g.dart` existe
- [ ] Exécuter `flutter analyze` (aucune erreur)
- [ ] Exécuter `dart format --set-exit-if-changed .` (formatage OK)

## Tests unitaires
- [ ] Exécuter tests Gemini:
  ```bash
  flutter test test/features/triage/data/datasources/triage_remote_datasource_test.dart
  ```
- [ ] Tous les 8 tests passent ✅
- [ ] Coverage > 80% pour datasource

## Test app (live)
- [ ] Exécuter `flutter run`
- [ ] App démarre sans erreur
- [ ] Navigate vers "Triage Intelligent"
- [ ] Entrer symptômes: "Fièvre depuis 3 jours, toux"
- [ ] Cliquer "Analyser mes symptômes"
- [ ] Voir loading spinner ~2-3s
- [ ] Voir résultat: Niveau (Bénin/Modéré/Urgent)
- [ ] Voir conseils immédiats
- [ ] Voir "Modèle: gemini-1.5-flash"

## Debugging (si erreurs)
- [ ] Vérifier logs: `flutter logs | grep Triage`
- [ ] Chercher `ERROR` ou `Exception`
- [ ] Vérifier que GEMINI_API_KEY est non-vide dans `.env`
- [ ] Vérifier que quota n'est pas dépassé (1500 req/jour)
- [ ] Relancer build_runner si erreur parsing JSON

## Performance
- [ ] Temps réponse < 5s (normal: 2-3s)
- [ ] Pas de crash app pendant appel
- [ ] Interface responsive (pas de freeze)
- [ ] Logs sans erreur

## Intégration
- [ ] BLoC reçoit TriageSuccess state
- [ ] Result persiste après fermeture/réouverture page
- [ ] Profil patient utilisé (voir logs)
- [ ] Erreurs affichées via SnackBar

## Prochain pas
- [ ] Lancer les tests SOS pour vérifier triggerEmergency
- [ ] Configurer Africa's Talking SMS
- [ ] Ajouter tests supplémentaires (target: 80% coverage)
- [ ] Performance profiling avec DevTools

---

## 🆘 Troubleshooting rapide

### "API key not valid"
```bash
dart run build_runner build --delete-conflicting-outputs
```

### "env.g.dart not found"
```bash
rm -rf .dart_tool/build
dart run build_runner build
```

### "JSON parsing error"
```bash
flutter logs | grep -i "triage\|gemini"
# Regarder la réponse brute
```

### "Quota exceeded"
```bash
# Attendre 24h ou ajouter billing Google Cloud
# Pour dev: OK, on va jamais dépasser 1500/jour
```

### "Request timeout"
- Vérifier connexion Internet
- Vérifier que pas de proxy bloquant Google
- Relancer l'app

### App crash au démarrage
```bash
# Vérifier que SUPABASE_URL et SUPABASE_ANON_KEY sont remplies
# Si vides: app crash avant même d'arriver à Triage
```

---

## 📊 Résumé des changements

| Fichier | Changement | Impact |
|---------|-----------|--------|
| `injection.dart` | `Env.geminiApiKey` | ✅ DI fixed |
| `triage_remote_datasource.dart` | +logging, +fallback, +validation | ✅ Robuste |
| `triage_result_model.dart` | +parsing intelligent, +defaults | ✅ Flexible |
| `triage_page.dart` | Better UX, dynamic profile | ✅ User-friendly |
| `test/...datasource_test.dart` | +8 tests | ✅ Tested |

---

**Date:** 21 mai 2026
**Status:** ✅ Ready to validate
**Test Time:** ~30 minutes
