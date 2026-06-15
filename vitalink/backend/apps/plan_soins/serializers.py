from rest_framework import serializers
from .models import CarePlan, PrescribedMedication


class PrescribedMedicationSerializer(serializers.ModelSerializer):
    class Meta:
        model = PrescribedMedication
        fields = ['id', 'nom', 'dosage', 'frequence', 'duree', 'ordre']
        read_only_fields = ['id']


class CarePlanSerializer(serializers.ModelSerializer):
    medications = PrescribedMedicationSerializer(many=True, read_only=True)

    class Meta:
        model = CarePlan
        fields = ['id', 'motif', 'diagnostic', 'conseils', 'medecin',
                  'specialite_medecin', 'date_consultation', 'prochain_rdv',
                  'lieu_rdv', 'signaux_alarme', 'actif', 'medications',
                  'created_at', 'updated_at']
        read_only_fields = ['id', 'user', 'created_at', 'updated_at']


class CarePlanCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model = CarePlan
        fields = ['id', 'motif', 'diagnostic', 'conseils', 'medecin',
                  'specialite_medecin', 'date_consultation', 'prochain_rdv',
                  'lieu_rdv', 'signaux_alarme']
        read_only_fields = ['id', 'user']
