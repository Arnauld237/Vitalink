from rest_framework import serializers
from .models import Medication, VitalSign, MedicalAppointment


class MedicationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Medication
        fields = ['id', 'nom', 'dosage', 'frequence', 'heure_prevue',
                  'est_pris', 'date', 'notes', 'created_at', 'updated_at']
        read_only_fields = ['id', 'user', 'created_at', 'updated_at']


class VitalSignSerializer(serializers.ModelSerializer):
    class Meta:
        model = VitalSign
        fields = ['id', 'type_mesure', 'valeur', 'unite', 'date_prise',
                  'notes', 'created_at']
        read_only_fields = ['id', 'user', 'created_at']


class MedicalAppointmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = MedicalAppointment
        fields = ['id', 'medecin', 'specialite', 'lieu', 'date_rendez_vous',
                  'notes', 'est_termine', 'created_at', 'updated_at']
        read_only_fields = ['id', 'user', 'created_at', 'updated_at']
