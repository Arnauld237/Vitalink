# Guide d'exécution de VitaLink sur appareil physique Android

Ce guide vous explique comment lancer l'application VitaLink sur votre téléphone Android physique via le réseau Wi-Fi local.

## Configuration actuelle
- **Adresse IP détectée** : `192.168.100.182`
- **Serveur Backend** : Django sur le port `8000`
- **Application Mobile** : Flutter

---

## Étape 1 : Démarrer le Backend Django

Ouvrez un terminal dans le dossier `backend` et exécutez la commande suivante pour que le serveur soit accessible sur tout le réseau local :

```bash
cd backend
python manage.py runserver 0.0.0.0:8000
```

*Note : Le serveur doit rester allumé pendant toute la durée du test.*

---

## Étape 2 : Connecter votre téléphone Android

1. Connectez votre téléphone au **même réseau Wi-Fi** que votre ordinateur.
2. Activez le **Débogage USB** dans les "Options pour les développeurs" de votre téléphone.
3. Branchez votre téléphone à l'ordinateur via USB (ou utilisez le débogage sans fil ADB).
4. Vérifiez que votre appareil est détecté :

```bash
flutter devices
```

---

## Étape 3 : Lancer l'application Flutter

Dans un nouveau terminal, placez-vous dans le dossier `frontend` et lancez l'application :

```bash
cd frontend
flutter run
```

---

## Résumé des modifications effectuées
- **Django (settings.py)** : `ALLOWED_HOSTS` et `CORS_ALLOWED_ORIGINS` mis à jour avec l'IP `192.168.100.182`.
- **Flutter (api_config.dart)** : `baseUrl` mis à jour avec `http://192.168.100.182:8000`.
- **Android (AndroidManifest.xml)** : Vérification de `usesCleartextTraffic="true"` pour autoriser le HTTP.

---
*Généré automatiquement par l'assistant de configuration VitaLink.*
