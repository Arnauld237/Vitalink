from rest_framework import serializers
from .models import EpidemicAlert, VaccinationRecord, PreventionTip


class EpidemicAlertSerializer(serializers.ModelSerializer):
    class Meta:
        model = EpidemicAlert
        fields = ['id', 'titre', 'message', 'region', 'niveau_risque',
                  'actif', 'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']


class VaccinationRecordSerializer(serializers.ModelSerializer):
    class Meta:
        model = VaccinationRecord
        fields = ['id', 'nom_vaccin', 'statut', 'date_administration',
                  'date_rappel', 'notes', 'created_at', 'updated_at']
        read_only_fields = ['id', 'user', 'created_at', 'updated_at']


class PreventionTipSerializer(serializers.ModelSerializer):
    class Meta:
        model = PreventionTip
        fields = ['id', 'titre', 'conseil', 'categorie', 'icon',
                  'actif', 'ordre', 'created_at']
        read_only_fields = ['id', 'created_at']
