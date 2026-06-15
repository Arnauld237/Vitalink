from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.decorators import action
from django.db.models import Q
from .models import SOSAlert, UserPresence
from .serializers import (
    SOSAlertSerializer, SOSAlertNearbySerializer,
    UserPresenceSerializer, AcceptAlertSerializer, SendSMSSerializer,
)
import logging
from django.utils.timezone import now

logger = logging.getLogger(__name__)


class SOSAlertListCreateView(generics.ListCreateAPIView):
    """Vue pour lister et créer des alertes SOS."""
    
    serializer_class = SOSAlertSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return SOSAlert.objects.filter(patient=self.request.user)

    def perform_create(self, serializer):
        serializer.save(patient=self.request.user)


class SOSAlertDetailView(generics.RetrieveUpdateAPIView):
    """Vue pour consulter et mettre à jour une alerte."""
    
    serializer_class = SOSAlertSerializer
    permission_classes = [permissions.IsAuthenticated]
    queryset = SOSAlert.objects.all()


class SOSAlertNearbyView(generics.ListAPIView):
    """Vue pour trouver les alertes à proximité d'un geohash."""
    
    serializer_class = SOSAlertSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        geohash = self.request.query_params.get('geohash', '')
        if not geohash:
            return SOSAlert.objects.none()
        
        # Filtrer par préfixe de geohash (5 premiers caractères ~4.9km)
        prefix = geohash[:5]
        return SOSAlert.objects.filter(
            statut='actif',
            geohash__startswith=prefix,
        ).exclude(patient=self.request.user)[:50]


class SOSAlertAcceptView(generics.GenericAPIView):
    """Vue pour accepter une alerte en tant que répondant."""
    
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        try:
            alert = SOSAlert.objects.get(pk=pk)
            if alert.statut != 'actif':
                return Response(
                    {'detail': "L'alerte n'est plus active"},
                    status=status.HTTP_400_BAD_REQUEST,
                )
            
            alert.statut = 'pris_en_charge'
            alert.pris_en_charge_a = now()
            alert.pris_en_charge_par = request.user
            
            # Ajouter le répondant
            repondants = alert.repondants or []
            if str(request.user.id) not in repondants:
                repondants.append(str(request.user.id))
            alert.repondants = repondants
            
            alert.save()
            return Response(SOSAlertSerializer(alert).data)
        except SOSAlert.DoesNotExist:
            return Response(status=status.HTTP_404_NOT_FOUND)


class SOSAlertRespondView(generics.GenericAPIView):
    """Vue pour ajouter un répondant à une alerte."""
    
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        try:
            alert = SOSAlert.objects.get(pk=pk)
            repondants = alert.repondants or []
            user_id_str = str(request.user.id)
            
            if user_id_str not in repondants:
                repondants.append(user_id_str)
                alert.repondants = repondants
                alert.save()
            
            return Response({'status': 'ok', 'repondants': repondants})
        except SOSAlert.DoesNotExist:
            return Response(status=status.HTTP_404_NOT_FOUND)


class SOSAlertNotifyView(generics.GenericAPIView):
    """Vue pour notifier les utilisateurs proches d'une alerte."""
    
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, pk):
        # TODO: Implémenter les notifications push via WebSocket
        logger.info(f"[SOS] Notification pour alerte {pk} demandée")
        return Response({'status': 'notified'})


class SOSPresenceView(generics.RetrieveUpdateAPIView):
    """Vue pour gérer la présence de l'utilisateur connecté."""
    
    serializer_class = UserPresenceSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        presence, _ = UserPresence.objects.get_or_create(user=self.request.user)
        return presence

    def perform_update(self, serializer):
        serializer.save(user=self.request.user)


class SOSPresenceNearbyView(generics.ListAPIView):
    """Vue pour trouver les utilisateurs disponibles à proximité."""
    
    serializer_class = UserPresenceSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        latitude = self.request.query_params.get('latitude')
        longitude = self.request.query_params.get('longitude')
        rayon = int(self.request.query_params.get('rayon', 100))
        
        if not latitude or not longitude:
            return UserPresence.objects.none()
        
        lat = float(latitude)
        lon = float(longitude)
        
        # Filtre par bounding box (~1° latitude = 111km)
        import math
        deg_offset = rayon / 111000.0
        lon_offset = deg_offset / math.cos(math.radians(lat)) if abs(lat) < 90 else deg_offset
        
        return UserPresence.objects.filter(
            est_disponible=True,
            latitude__gte=lat - deg_offset,
            latitude__lte=lat + deg_offset,
            longitude__gte=lon - lon_offset,
            longitude__lte=lon + lon_offset,
        ).exclude(user=self.request.user)[:20]


class SOSSendSMSView(generics.GenericAPIView):
    """Vue pour envoyer un SMS via Africa's Talking."""
    
    serializer_class = SendSMSSerializer
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        
        # TODO: Implémenter l'envoi SMS via Africa's Talking
        logger.info(f"[SOS] SMS à envoyer à {serializer.validated_data['telephone']}")
        
        return Response({'status': 'sms_sent', 'to': serializer.validated_data['telephone']})
