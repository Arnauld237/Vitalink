from rest_framework import serializers
from .models import SOSAlert, UserPresence
from django.contrib.auth import get_user_model

User = get_user_model()


class SOSAlertSerializer(serializers.ModelSerializer):
    """Sérialiseur pour les alertes SOS."""
    
    class Meta:
        model = SOSAlert
        fields = [
            'id', 'patient', 'patient_prenom', 'patient_groupe_sanguin',
            'patient_allergies', 'patient_traitements',
            'latitude', 'longitude', 'geohash', 'rayon',
            'statut', 'declenche_a', 'pris_en_charge_a',
            'pris_en_charge_par', 'repondants', 'pass_qr_code_data',
        ]
        read_only_fields = ['id', 'declenche_a', 'statut']

    def create(self, validated_data):
        validated_data['patient'] = self.context['request'].user
        if not validated_data.get('patient_prenom'):
            validated_data['patient_prenom'] = self.context['request'].user.display_name or 'Patient'
        return super().create(validated_data)


class SOSAlertNearbySerializer(serializers.Serializer):
    """Sérialiseur pour la requête d'alertes à proximité."""
    
    geohash = serializers.CharField(max_length=20)
    latitude = serializers.FloatField(required=False)
    longitude = serializers.FloatField(required=False)
    rayon = serializers.IntegerField(default=50)


class UserPresenceSerializer(serializers.ModelSerializer):
    """Sérialiseur pour la présence utilisateur."""
    
    class Meta:
        model = UserPresence
        fields = [
            'user', 'latitude', 'longitude', 'geohash',
            'derniere_maj', 'est_disponible', 'role_sante',
        ]
        read_only_fields = ['derniere_maj']


class AcceptAlertSerializer(serializers.Serializer):
    """Sérialiseur pour accepter une alerte."""
    
    user_id = serializers.CharField()


class SendSMSSerializer(serializers.Serializer):
    """Sérialiseur pour l'envoi de SMS."""
    
    telephone = serializers.CharField(max_length=20)
    message = serializers.CharField(max_length=160)
