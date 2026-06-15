from rest_framework import serializers
from .models import ConsultationSession


class ConsultationSessionSerializer(serializers.ModelSerializer):
    class Meta:
        model = ConsultationSession
        fields = ['id', 'medecin_nom', 'medecin_specialite', 'room_name',
                  'statut', 'date_debut', 'date_fin', 'date_planification', 'notes']
        read_only_fields = ['id', 'user', 'date_planification']


class ConsultationSessionCreateSerializer(serializers.Serializer):
    medecin_nom = serializers.CharField(max_length=200)
    medecin_specialite = serializers.CharField(max_length=200, default='', required=False)
    room_name = serializers.CharField(max_length=200, required=False)

    def validate_room_name(self, value):
        if value and ConsultationSession.objects.filter(
            room_name=value, statut__in=['planifiee', 'en_cours']
        ).exists():
            raise serializers.ValidationError("Cette salle est déjà utilisée")
        return value
