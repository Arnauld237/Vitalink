from rest_framework import generics, permissions, status
from rest_framework.response import Response
from .models import TriageResult
from .serializers import TriageResultSerializer, AnalyseSymptomesSerializer
from .gemini_service import GeminiService
from decouple import config
import logging

logger = logging.getLogger(__name__)

# Instance unique du service Gemini (initialisé avec la clé du .env)
_api_key = config('GEMINI_API_KEY', default='')
gemini_service = GeminiService(api_key=_api_key) if _api_key else GeminiService()


class TriageAnalyseView(generics.GenericAPIView):
    """Vue pour analyser des symptômes via l'IA (Gemini)."""
    
    serializer_class = AnalyseSymptomesSerializer
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        symptomes = serializer.validated_data['symptomes']
        profil_patient = serializer.validated_data.get('profil_patient', {})
        mode_saisie = serializer.validated_data.get('mode_saisie', 'texte')
        
        # Appel à l'API Gemini
        try:
            gemini_result = gemini_service.analyser_symptomes(
                symptomes=symptomes,
                profil_patient=profil_patient,
            )
            niveau = gemini_result.get('niveau', 'modere').lower()
            resume = gemini_result.get('resume', '')
            conseils = gemini_result.get('conseils_immediats', [])
            facteurs = gemini_result.get('facteurs_risque', [])
            logger.info(f"[Triage] Analyse Gemini réussie: niveau={niveau}")
        except Exception as e:
            logger.warning(f"[Triage] Échec appel Gemini, fallback: {e}")
            # Fallback en cas d'erreur Gemini
            niveau = 'modere'
            resume = f"Analyse des symptômes: {symptomes[:100]}..."
            conseils = [
                "Consultez un médecin dans les 24 heures",
                "Reposez-vous et hydratez-vous",
            ]
            facteurs = ["Fièvre persistante", "Douleur localisée"]
        
        result = TriageResult.objects.create(
            user=request.user,
            symptomes=symptomes,
            niveau=niveau,
            resume=resume,
            conseils_immediats=conseils,
            facteurs_risque=facteurs,
            profil_patient=profil_patient,
            mode_saisie=mode_saisie,
        )
        
        logger.info(f"[Triage] Analyse créée: {result.id} - niveau: {result.niveau}")
        return Response(TriageResultSerializer(result).data, status=status.HTTP_201_CREATED)


class TriageHistoryView(generics.ListAPIView):
    """Vue pour l'historique des triages de l'utilisateur."""
    
    serializer_class = TriageResultSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return TriageResult.objects.filter(user=self.request.user)[:50]


class TriageLastResultView(generics.RetrieveAPIView):
    """Vue pour récupérer le dernier résultat de triage."""
    
    serializer_class = TriageResultSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        return TriageResult.objects.filter(user=self.request.user).first()
