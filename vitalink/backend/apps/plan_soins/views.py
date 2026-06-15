from rest_framework import generics, permissions, status
from rest_framework.response import Response
from .models import CarePlan, PrescribedMedication
from .serializers import (
    CarePlanSerializer, CarePlanCreateSerializer,
    PrescribedMedicationSerializer,
)


class CarePlanListCreateView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.request.method == 'POST':
            return CarePlanCreateSerializer
        return CarePlanSerializer

    def get_queryset(self):
        qs = CarePlan.objects.filter(user=self.request.user)
        only_active = self.request.query_params.get('actif')
        if only_active and only_active.lower() == 'true':
            qs = qs.filter(actif=True)
        return qs[:20]

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class CarePlanDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = CarePlanSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return CarePlan.objects.filter(user=self.request.user)


class PrescribedMedicationCreateView(generics.CreateAPIView):
    serializer_class = PrescribedMedicationSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        care_plan_id = self.kwargs.get('care_plan_pk')
        try:
            care_plan = CarePlan.objects.get(id=care_plan_id, user=self.request.user)
            serializer.save(care_plan=care_plan)
        except CarePlan.DoesNotExist:
            from rest_framework.exceptions import NotFound
            raise NotFound('Plan de soins non trouvé')
