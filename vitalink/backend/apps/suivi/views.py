from rest_framework import generics, permissions, status
from rest_framework.response import Response
from .models import Medication, VitalSign, MedicalAppointment
from .serializers import (
    MedicationSerializer, VitalSignSerializer,
    MedicalAppointmentSerializer,
)


class MedicationListCreateView(generics.ListCreateAPIView):
    serializer_class = MedicationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Medication.objects.filter(user=self.request.user)[:50]

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class MedicationDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = MedicationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Medication.objects.filter(user=self.request.user)


class MedicationTodayView(generics.ListAPIView):
    serializer_class = MedicationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        from django.utils import timezone
        today = timezone.now().date()
        return Medication.objects.filter(user=self.request.user, date=today)


class VitalSignListCreateView(generics.ListCreateAPIView):
    serializer_class = VitalSignSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        qs = VitalSign.objects.filter(user=self.request.user)
        type_filter = self.request.query_params.get('type')
        if type_filter:
            qs = qs.filter(type_mesure=type_filter)
        return qs[:100]

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class VitalSignLastView(generics.RetrieveAPIView):
    serializer_class = VitalSignSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        type_mesure = self.kwargs.get('type_mesure')
        return VitalSign.objects.filter(
            user=self.request.user,
            type_mesure=type_mesure,
        ).first()


class AppointmentListCreateView(generics.ListCreateAPIView):
    serializer_class = MedicalAppointmentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        qs = MedicalAppointment.objects.filter(user=self.request.user)
        only_future = self.request.query_params.get('futur')
        if only_future and only_future.lower() == 'true':
            from django.utils import timezone
            qs = qs.filter(date_rendez_vous__gte=timezone.now())
        return qs[:50]

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class AppointmentDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = MedicalAppointmentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return MedicalAppointment.objects.filter(user=self.request.user)
