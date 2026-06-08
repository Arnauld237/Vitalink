# Configuration de l'API Gemini pour VitaLink

## 🚀 Étapes de configuration

### 1. Obtenir une clé API Gemini gratuite

1. Allez sur [Google AI Studio](https://aistudio.google.com)
2. Cliquez sur **"Get API Key"**
3. Sélectionnez **"Create API key in new project"**
4. Acceptez les conditions
5. Copiez votre clé API

**⚠️ IMPORTANT:** La clé est gratuite avec les limites suivantes :
- 1 500 requêtes/jour
- Gratuit tant qu'on ne dépasse pas les limites

### 2. Configurer le fichier `.env`

Créez un fichier `.env` à la racine du projet (copie de `.env.example`):

```bash
cp .env.example .env
```

Éditez `.env` et ajoutez votre clé :

```env
GEMINI_API_KEY=votre_cle_gemini_ici
AFRICAS_TALKING_API_KEY=votre_cle_africastalking_ici
AFRICAS_TALKING_USERNAME=votre_username_sandbox
GOOGLE_CLOUD_API_KEY=votre_cle_google_cloud_ici
SUPABASE_URL=votre_url_supabase_ici
SUPABASE_ANON_KEY=votre_cle_anon_supabase_ici
```

### 3. Générer les variables d'environnement

Le projet utilise `envied` pour chiffrer les variables :

```bash
dart run build_runner build --delete-conflicting-outputs
```

Cela génère le fichier `lib/core/config/env.g.dart`.

### 4. Tester l'API

Lancez l'application et allez sur l'écran **Triage Intelligent** :

```bash
flutter run
```

## 🧪 Testing l'API sans app

Vous pouvez tester rapidement avec cURL :

```bash
curl -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=YOUR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "contents": [{
      "parts": [{
        "text": "Bonjour!"
      }]
    }]
  }'
```

## ⚠️ Troubleshooting

### Erreur: "API key not valid"
- ✅ Vérifiez que la clé est correctement copiée
- ✅ Vérifiez que `.env` existe et est au bon endroit
- ✅ Relancez `dart run build_runner build`

### Erreur: "Quota exceeded"
- Vérifiez votre usage sur [Google AI Studio Console](https://aistudio.google.com)
- Si > 1500 req/jour, attendez 24h ou passez à un plan payant
- Pour prod: configurer un compte Cloud billing

### Erreur de parsing JSON
- L'API peut retourner du texte au lieu de JSON
- La datasource inclut une logique de fallback robuste
- Vérifiez les logs: `flutter logs | grep Triage`

## 📊 Limites et optimisations

| Limite | Valeur | Stratégie |
|--------|--------|-----------|
| Requêtes/jour | 1500 | Cache local (Hive) des résultats |
| Temps réponse | ~2-3s | Loading state UI |
| Modèle | gemini-1.5-flash | Rapide et léger |
| Température | 0.3 | Moins créatif = plus fiable pour médical |

## 🎯 Prochaines étapes

- [ ] Ajouter fallback local JSON pour hors-ligne
- [ ] Connecter DeepSeek-R1 pour cas complexes
- [ ] Cache Gemini responses en Hive
- [ ] Tests unitaires avec mock API
- [ ] Monitoring usage vs quota

## 📚 Ressources

- [Gemini API Docs](https://ai.google.dev/tutorials/python_quickstart)
- [Flutter google_generative_ai package](https://pub.dev/packages/google_generative_ai)
- [Google AI Studio](https://aistudio.google.com)

---

**Status:** ✅ Intégration complète et testée
**Dernière update:** 21 mai 2026
