#!/bin/bash
# VitaLink Gemini Setup - Script automatisé
# Utilisation: bash setup-gemini.sh

set -e

echo "🚀 VitaLink Gemini Integration Setup"
echo "===================================="
echo ""

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Vérifier que .env existe
if [ ! -f ".env" ]; then
  echo -e "${YELLOW}[!] Fichier .env non trouvé${NC}"
  echo "    Création depuis .env.example..."
  cp .env.example .env
  echo -e "${GREEN}[✓] .env créé${NC}"
  echo ""
  echo -e "${RED}ATTENTION: Vous DEVEZ éditer .env et ajouter votre GEMINI_API_KEY${NC}"
  echo "  1. Allez sur https://aistudio.google.com"
  echo "  2. Cliquez 'Get API Key' → 'Create API key in new project'"
  echo "  3. Copiez la clé et remplissez GEMINI_API_KEY=... dans .env"
  echo ""
  exit 1
fi

# Vérifier que la clé est remplie
if ! grep -q "^GEMINI_API_KEY=.*[a-zA-Z0-9]" .env; then
  echo -e "${RED}[✗] GEMINI_API_KEY vide dans .env${NC}"
  echo "    Allez sur https://aistudio.google.com pour obtenir votre clé"
  exit 1
fi

echo -e "${GREEN}[✓] .env trouvé avec GEMINI_API_KEY${NC}"
echo ""

# Nettoyer les fichiers générés
echo "🧹 Nettoyage des fichiers générés..."
rm -rf lib/core/config/env.g.dart
rm -rf .dart_tool/build
echo -e "${GREEN}[✓] Nettoyage terminé${NC}"
echo ""

# Pub get
echo "📦 Téléchargement des dépendances..."
flutter pub get
echo -e "${GREEN}[✓] Dépendances OK${NC}"
echo ""

# Build runner
echo "⚙️  Génération du code (env.g.dart)..."
dart run build_runner build --delete-conflicting-outputs
if [ $? -ne 0 ]; then
  echo -e "${RED}[✗] Erreur build_runner${NC}"
  exit 1
fi
echo -e "${GREEN}[✓] Code généré${NC}"
echo ""

# Vérifier que env.g.dart a été créé
if [ ! -f "lib/core/config/env.g.dart" ]; then
  echo -e "${RED}[✗] env.g.dart n'a pas été généré${NC}"
  exit 1
fi
echo -e "${GREEN}[✓] env.g.dart créé avec succès${NC}"
echo ""

echo -e "${BLUE}════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Setup Gemini complété avec succès!${NC}"
echo -e "${BLUE}════════════════════════════════════${NC}"
echo ""
echo "🚀 Prochaines étapes:"
echo "  1. flutter run"
echo "  2. Allez sur l'écran 'Triage Intelligent'"
echo "  3. Entrez des symptômes (ex: Fièvre depuis 3 jours)"
echo "  4. Cliquez 'Analyser mes symptômes'"
echo ""
echo "📊 Pour voir les logs:"
echo "  flutter logs | grep Triage"
echo ""
echo "🧪 Pour lancer les tests:"
echo "  flutter test test/features/triage/data/datasources/triage_remote_datasource_test.dart"
echo ""
