"""
Service Gemini pour le triage médical VitaLink.
Reprend l'implémentation Flutter (triage_remote_datasource.dart)
et l'adapte en Python avec le SDK google-genai.
"""
import json
import logging
from typing import Optional
from google import genai
from google.genai import types
from decouple import config

logger = logging.getLogger(__name__)

# System prompt camerounais pour Gemini (identique à la version Flutter)
SYSTEM_PROMPT = """
Tu es un assistant de triage médical pour VitaLink, une application de suivi médical pour les populations camerounaises.

CONTEXTE ÉPIDÉMIOLOGIQUE CAMEROUN:
- Paludisme: 35% des consultations
- VIH/SIDA: Prévalence 3,4%
- Tuberculose: Maladie importante
- Choléra: Risque saisonnier
- Hypertension artérielle: Très courant
- Diabète de type 2: En augmentation

RÔLE ET RESPONSABILITÉS:
- Tu fournis une évaluation rapide et fiable
- Tu NE poses JAMAIS de diagnostic définitif
- Tu ORIENTES uniquement par niveau: Bénin | Modéré | Urgent
- Tu recommandes toujours la consultation médicale
- Tu priorises TOUJOURS la sécurité

CRITICAL: Répondre UNIQUEMENT en JSON valide.
"""


class GeminiService:
    """Service d'appel à l'API Gemini pour le triage médical."""

    def __init__(self, api_key: Optional[str] = None):
        self.api_key = api_key or config('GEMINI_API_KEY', default='')
        self._client: Optional[genai.Client] = None

    @property
    def client(self) -> genai.Client:
        if self._client is None:
            if not self.api_key:
                raise ValueError(
                    "GEMINI_API_KEY non configurée. "
                    "Ajoutez GEMINI_API_KEY=votre_cle dans le fichier .env"
                )
            self._client = genai.Client(api_key=self.api_key)
        return self._client

    def build_user_prompt(
        self,
        symptomes: str,
        profil_patient: dict,
    ) -> str:
        """Construit le prompt utilisateur avec contexte patient.
        Identique à buildUserPrompt() dans la version Flutter."""
        sexe = profil_patient.get('sexe', 'Non précisé')
        age = profil_patient.get('age', 'Non précisé')
        antecedents = profil_patient.get('antecedents', 'Aucun')
        pathologies = profil_patient.get('pathologiesChroniques', 'Aucune')
        allergies_raw = profil_patient.get('allergies', [])
        if isinstance(allergies_raw, list):
            allergies = ', '.join(allergies_raw) if allergies_raw else 'Aucune'
        else:
            allergies = str(allergies_raw)

        return f"""
PROFIL PATIENT:
- Sexe: {sexe}
- Âge: {age} ans
- Antécédents: {antecedents}
- Pathologies chroniques: {pathologies}
- Allergies: {allergies}

SYMPTÔMES DÉCRITS: {symptomes}

INSTRUCTIONS:
1. Évaluer le niveau d'urgence: Bénin | Modéré | Urgent
2. En cas de doute, classer TOUJOURS Urgent
3. Prioriser les pathologies locales camerounaises (paludisme, VIH, TB, choléra, HTA, diabète)
4. Retourner EXCLUSIVEMENT ce format JSON:
{{
  "niveau": "Bénin|Modéré|Urgent",
  "resume": "Résumé court de l'évaluation",
  "conseils_immediats": ["Conseil 1", "Conseil 2"],
  "facteurs_risque": ["Facteur 1", "Facteur 2"]
}}
"""

    def parse_gemini_response(self, raw_response: str) -> dict:
        """Parse la réponse Gemini et extrait le JSON valide.
        Identique à parseGeminiResponse() dans la version Flutter."""
        cleaned = raw_response.strip()

        # Nettoyer les blocs de code markdown
        if cleaned.startswith('```json'):
            cleaned = cleaned.removeprefix('```json')
            if cleaned.endswith('```'):
                cleaned = cleaned.removesuffix('```')
        elif cleaned.startswith('```'):
            cleaned = cleaned.removeprefix('```')
            if cleaned.endswith('```'):
                cleaned = cleaned.removesuffix('```')

        cleaned = cleaned.strip()
        result = json.loads(cleaned)

        if 'niveau' not in result or 'resume' not in result:
            raise ValueError("Réponse Gemini manque des champs obligatoires")

        return result

    def analyser_symptomes(
        self,
        symptomes: str,
        profil_patient: dict,
    ) -> dict:
        """Analyse les symptômes via Gemini et retourne un dict structuré.
        
        Returns:
            dict avec les clés: niveau, resume, conseils_immediats, facteurs_risque
        
        Raises:
            ValueError: si les symptômes sont vides ou si la réponse est invalide
            Exception: pour les erreurs API ou de parsing
        """
        if not symptomes or not symptomes.strip():
            raise ValueError("Les symptômes ne peuvent pas être vides")

        logger.info(f"[Gemini] Analyse des symptômes: {symptomes[:100]}...")

        user_prompt = self.build_user_prompt(symptomes, profil_patient)

        # Appel à Gemini avec system instruction
        chat = self.client.chats.create(
            model="gemini-1.5-flash",
            config=types.GenerateContentConfig(
                system_instruction=SYSTEM_PROMPT,
                response_mime_type="application/json",
                temperature=0.3,
            ),
        )

        response = chat.send_message(user_prompt)

        if not response.text or not response.text.strip():
            raise ValueError("Réponse vide de Gemini")

        logger.info(f"[Gemini] Réponse brute: {response.text[:200]}...")

        result = self.parse_gemini_response(response.text)

        logger.info(f"[Gemini] Résultat: Niveau={result.get('niveau')}")
        return result
