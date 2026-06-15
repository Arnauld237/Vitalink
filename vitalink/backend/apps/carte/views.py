import math
from rest_framework import generics, permissions, filters
from django_filters.rest_framework import DjangoFilterBackend
from .models import HealthStructure
from .serializers import HealthStructureSerializer


class HealthStructureListView(generics.ListAPIView):
    serializer_class = HealthStructureSerializer
    permission_classes = [permissions.AllowAny]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['type', 'est_ouverte']
    search_fields = ['nom', 'adresse', 'services']
    ordering_fields = ['nom', 'created_at']
    ordering = ['nom']

    def get_queryset(self):
        return HealthStructure.objects.all()[:100]


class HealthStructureNearbyView(generics.ListAPIView):
    serializer_class = HealthStructureSerializer
    permission_classes = [permissions.AllowAny]

    def get_queryset(self):
        qs = HealthStructure.objects.all()
        lat = self.request.query_params.get('lat')
        lon = self.request.query_params.get('lon')
        rayon = float(self.request.query_params.get('rayon', 5000))

        if lat and lon:
            try:
                lat = float(lat)
                lon = float(lon)
                deg_offset = rayon / 111000.0
                lat_min = lat - deg_offset
                lat_max = lat + deg_offset
                if abs(lat) < 90:
                    lon_offset = deg_offset / abs(math.cos(math.radians(lat)))
                else:
                    lon_offset = deg_offset
                lon_min = lon - lon_offset
                lon_max = lon + lon_offset
                qs = qs.filter(
                    latitude__gte=lat_min, latitude__lte=lat_max,
                    longitude__gte=lon_min, longitude__lte=lon_max,
                )
            except (ValueError, TypeError):
                pass
        type_filter = self.request.query_params.get('type')
        if type_filter:
            qs = qs.filter(type=type_filter)
        return qs[:50]


class HealthStructureDetailView(generics.RetrieveAPIView):
    queryset = HealthStructure.objects.all()
    serializer_class = HealthStructureSerializer
    permission_classes = [permissions.AllowAny]
