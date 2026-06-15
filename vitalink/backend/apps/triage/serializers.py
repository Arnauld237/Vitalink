from rest_framework import serializers
from .models import TriageResult


class TriageResultSerializer(serializers.ModelSerializer):
    """Sérialiseur pour les résultats de triage."""
    
    class Meta:
        model = TriageResult
        fields = [
            'id', 'user', 'symptomes', 'niveau', 'resume',
            'conseils_immediats', 'facteurs_risque',
            'profil_patient', 'mode_saisie', 'created_at',
        ]
        read_only_fields = ['id', 'created_at', 'user']


class AnalyseSymptomesSerializer(serializers.Serializer):
    """Sérialiseur pour l'analyse de symptômes."""
    
    symptomes = serializers.CharField(max_length=2000)
    profil_patient = serializers.JSONField(default=dict, required=False)
    mode_saisie = serializers.CharField(default='texte', max_length=20)
