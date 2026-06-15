Analyse l'ensemble du projet Flutter et Django et effectue automatiquement toutes les configurations nécessaires pour permettre l'exécution et le débogage de l'application sur un téléphone Android physique connecté au même réseau Wi-Fi que la machine de développement.

Tâches à réaliser :

1. Backend Django
   - Vérifier que le serveur Django peut être lancé sur toutes les interfaces réseau.
   - Modifier la configuration pour utiliser :
     python manage.py runserver 0.0.0.0:8000
   - Vérifier et mettre à jour ALLOWED_HOSTS dans settings.py afin d'autoriser les connexions depuis le réseau local.
   - Vérifier la configuration CORS si django-cors-headers est installé.
   - Ajouter ou corriger les paramètres nécessaires pour accepter les requêtes provenant de l'application Flutter.
   - Vérifier que les endpoints API sont accessibles depuis un appareil externe.

2. Détection automatique de l'adresse IP locale
   - Identifier l'adresse IPv4 locale de la machine.
   - Remplacer toutes les références à :
       localhost
       127.0.0.1
       10.0.2.2
     par l'adresse IP locale appropriée lorsqu'elles sont utilisées pour accéder au backend Django depuis Flutter.
   - Centraliser cette configuration dans un fichier dédié si ce n'est pas déjà le cas.

3. Application Flutter
   - Rechercher toutes les URLs d'API dans le projet.
   - Remplacer les URLs locales incompatibles avec un appareil physique.
   - Créer ou mettre à jour une classe ApiConfig contenant une variable unique baseUrl.
   - Mettre à jour tous les services utilisant HTTP ou Dio pour utiliser cette configuration centralisée.
   - Vérifier que les requêtes API utilisent correctement cette variable.

4. Android
   - Vérifier AndroidManifest.xml.
   - Activer :
       android:usesCleartextTraffic="true"
     si le backend utilise HTTP.
   - Ajouter les permissions réseau nécessaires :
       INTERNET
       ACCESS_NETWORK_STATE
   - Vérifier qu'aucune configuration n'empêche les connexions réseau locales.

5. Vérifications Flutter
   - Exécuter automatiquement :
       flutter pub get
       flutter analyze
   - Corriger les erreurs de configuration évidentes si possible.
   - Vérifier que l'application compile sans erreur.

6. Script d'exécution
   - Générer un script ou une documentation permettant de :
       démarrer Django
       détecter le téléphone
       lancer flutter run
   - Ajouter des commentaires expliquant chaque étape.

7. Rapport final
   - Produire un résumé détaillé des fichiers modifiés.
   - Afficher l'adresse IP utilisée.
   - Lister les commandes à exécuter pour lancer l'application sur le téléphone.

Ne pas modifier la logique métier de l'application.
Ne modifier que les éléments liés à la configuration, au réseau, au déploiement local et au débogage sur appareil physique.
Créer les fichiers manquants si nécessaire et appliquer directement les changements dans le projet.