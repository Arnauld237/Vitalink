import uuid
from rest_framework import generics, permissions, status
from rest_framework.response import Response
from .models import ConsultationSession
from .serializers import (
    ConsultationSessionSerializer,
    ConsultationSessionCreateSerializer,
)


class ConsultationSessionListCreateView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]

    def get_serializer_class(self):
        if self.request.method == 'POST':
            return ConsultationSessionCreateSerializer
        return ConsultationSessionSerializer

    def get_queryset(self):
        return ConsultationSession.objects.filter(user=self.request.user)[:30]

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        room_name = serializer.validated_data.get(
            'room_name',
            f"vitalink-{uuid.uuid4().hex[:8]}",
        )
        session = ConsultationSession.objects.create(
            user=request.user,
            medecin_nom=serializer.validated_data['medecin_nom'],
            medecin_specialite=serializer.validated_data.get(
                'medecin_specialite', ''
            ),
            room_name=room_name,
        )
        return Response(
            ConsultationSessionSerializer(session).data,
            status=status.HTTP_201_CREATED,
        )


class ConsultationSessionDetailView(generics.RetrieveUpdateAPIView):
    serializer_class = ConsultationSessionSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return ConsultationSession.objects.filter(user=self.request.user)
