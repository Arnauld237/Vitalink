from rest_framework import serializers
from .models import HealthStructure


class HealthStructureSerializer(serializers.ModelSerializer):
    distance_km = serializers.SerializerMethodField()

    class Meta:
        model = HealthStructure
        fields = ['id', 'nom', 'type', 'adresse', 'latitude', 'longitude',
                  'telephone', 'horaires', 'services', 'est_ouverte',
                  'photo_url', 'distance_km', 'created_at']
        read_only_fields = ['id', 'created_at']

    def get_distance_km(self, obj):
        """Distance calculée côté client via le point de référence."""
        return None
