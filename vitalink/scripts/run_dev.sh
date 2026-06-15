#!/bin/bash
# ==============================================================================
# Script de démarrage VitaLink - Développement sur téléphone Android physique
# ==============================================================================
#
# Prérequis :
#   - Téléphone Android connecté en USB ET sur le même réseau Wi-Fi que le PC
#   - Débogage USB activé sur le téléphone
#   - Flutter SDK installé (version >= 3.22.0)
#   - Python 3 et Django installés
#
# Utilisation :
#   ./scripts/run_dev.sh
#
# ==============================================================================

set -e

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║            VitaLink - Démarrage développement               ║"
echo "╚══════════════════════════════════════════════════════════════╝"

# Couleurs pour le terminal
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Étape 1 : Détection de l'adresse IP locale
echo -e "\n${BLUE}[1/5] Détection de l'adresse IP locale...${NC}"

# Essayer différentes méthodes pour obtenir l'IP
LOCAL_IP=""
if command -v ip &> /dev/null; then
    LOCAL_IP=$(ip -4 addr show | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | grep -v '127.0.0.1' | head -1)
elif command -v ifconfig &> /dev/null; then
    LOCAL_IP=$(ifconfig | grep -Eo 'inet (addr:)?([0-9]*\.){3}[0-9]*' | grep -Eo '([0-9]*\.){3}[0-9]*' | grep -v '127.0.0.1' | head -1)
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
    # Windows (Git Bash)
    LOCAL_IP=$(ipconfig | findstr /i "IPv4" | head -1 | grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}')
fi

if [ -z "$LOCAL_IP" ]; then
    echo -e "${RED}⚠  Impossible de détecter l'IP automatiquement.${NC}"
    echo -e "${YELLOW}   Entrez l'adresse IP de cette machine (ex: 192.168.1.42) :${NC}"
    read -r LOCAL_IP
fi

echo -e "   Adresse IP détectée : ${GREEN}$LOCAL_IP${NC}"
echo -e "   URL du backend : ${GREEN}http://$LOCAL_IP:8000${NC}"

# Étape 2 : Installation des dépendances Python
echo -e "\n${BLUE}[2/5] Installation des dépendances Python...${NC}"
cd backend
pip install -r requirements.txt
cd ..

# Étape 3 : Migration Django et démarrage du serveur
echo -e "\n${BLUE}[3/5] Configuration du backend Django...${NC}"
cd backend

# Appliquer les migrations
echo -e "   Application des migrations..."
python manage.py migrate --run-syncdb

# Démarrer le serveur Django en arrière-plan sur toutes les interfaces
echo -e "   Démarrage du serveur Django sur ${GREEN}0.0.0.0:8000${NC}..."
python manage.py runserver 0.0.0.0:8000 &
DJANGO_PID=$!
echo -e "   PID Django : $DJANGO_PID"
cd ..

# Petite pause pour laisser Django démarrer
sleep 2

# Étape 4 : Détection du téléphone
echo -e "\n${BLUE}[4/5] Détection du téléphone Android...${NC}"

# Vérifier que le téléphone est connecté
if command -v adb &> /dev/null; then
    DEVICES=$(adb devices | grep -v "List of devices attached" | grep "device" | head -1)
    if [ -n "$DEVICES" ]; then
        echo -e "   ${GREEN}Téléphone détecté !${NC}"
        echo -e "   $DEVICES"
    else
        echo -e "${YELLOW}   Aucun téléphone détecté via adb.${NC}"
        echo -e "${YELLOW}   Vérifiez que le débogage USB est activé.${NC}"
    fi
else
    echo -e "${YELLOW}   adb non trouvé. Assurez-vous que Flutter est installé.${NC}"
fi

# Étape 5 : Lancement de l'application Flutter
echo -e "\n${BLUE}[5/5] Lancement de l'application Flutter...${NC}"
echo -e "   Utilisation de l'IP : ${GREEN}$LOCAL_IP${NC}"

# Configurer l'URL de l'API via variable d'environnement flutter
# (utilisé par ApiConfig.baseUrl via String.fromEnvironment('API_BASE_URL'))
cd frontend

# Compiler et lancer sur le téléphone connecté
echo -e "   ${YELLOW}flutter run --dart-define=API_BASE_URL=http://$LOCAL_IP:8000${NC}"
flutter run --dart-define=API_BASE_URL="http://$LOCAL_IP:8000"

# Nettoyage : arrêter Django quand Flutter est fermé
echo -e "\n${BLUE}Arrêt du serveur Django...${NC}"
kill $DJANGO_PID 2>/dev/null || true
echo -e "${GREEN}✓ Arrêté.${NC}"
