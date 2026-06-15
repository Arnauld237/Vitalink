from rest_framework import generics, permissions, filters
from django_filters.rest_framework import DjangoFilterBackend
from .models import EpidemicAlert, VaccinationRecord, PreventionTip
from .serializers import (
    EpidemicAlertSerializer, VaccinationRecordSerializer,
    PreventionTipSerializer,
)


class EpidemicAlertListView(generics.ListAPIView):
    serializer_class = EpidemicAlertSerializer
    permission_classes = [permissions.AllowAny]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['niveau_risque', 'region']
    search_fields = ['titre', 'message']
    ordering_fields = ['created_at', 'niveau_risque']
    ordering = ['-created_at']

    def get_queryset(self):
        return EpidemicAlert.objects.filter(actif=True)


class VaccinationRecordListCreateView(generics.ListCreateAPIView):
    serializer_class = VaccinationRecordSerializer
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['statut', 'nom_vaccin']
    search_fields = ['nom_vaccin', 'notes']
    ordering_fields = ['date_rappel', 'created_at']

    def get_queryset(self):
        return VaccinationRecord.objects.filter(user=self.request.user)

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class VaccinationRecordDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = VaccinationRecordSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return VaccinationRecord.objects.filter(user=self.request.user)


class PreventionTipListView(generics.ListAPIView):
    serializer_class = PreventionTipSerializer
    permission_classes = [permissions.AllowAny]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['categorie']
    search_fields = ['titre', 'conseil']
    ordering_fields = ['ordre', 'titre']
    ordering = ['ordre', 'titre']

    def get_queryset(self):
        return PreventionTip.objects.filter(actif=True)
