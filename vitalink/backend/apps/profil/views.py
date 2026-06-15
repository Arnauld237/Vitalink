from rest_framework import generics, permissions, status
from rest_framework.response import Response
from .models import Profil
from .serializers import ProfilSerializer


class ProfilMeView(generics.RetrieveUpdateAPIView):
    """Vue pour le profil de l'utilisateur connecté : GET/PATCH."""
    
    serializer_class = ProfilSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        profil, _ = Profil.objects.get_or_create(user=self.request.user)
        return profil

    def perform_update(self, serializer):
        serializer.save(user=self.request.user)


class ProfilDetailView(generics.RetrieveAPIView):
    """Vue pour consulter un profil par ID (pour les secouristes SOS)."""
    
    serializer_class = ProfilSerializer
    permission_classes = [permissions.IsAuthenticated]
    queryset = Profil.objects.all()


class ProfilCreateView(generics.CreateAPIView):
    """Vue pour créer un profil."""
    
    serializer_class = ProfilSerializer
    permission_classes = [permissions.IsAuthenticated]

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class ProfilDeleteView(generics.GenericAPIView):
    """Vue pour supprimer le profil de l'utilisateur connecté."""
    
    permission_classes = [permissions.IsAuthenticated]

    def delete(self, request):
        deleted, _ = Profil.objects.filter(user=request.user).delete()
        if deleted:
            return Response(status=status.HTTP_204_NO_CONTENT)
        return Response(
            {'detail': 'Profil non trouvé'},
            status=status.HTTP_404_NOT_FOUND,
        )


class ProfilExistsView(generics.GenericAPIView):
    """Vue pour vérifier si le profil existe."""
    
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        exists = Profil.objects.filter(user=request.user).exists()
        return Response({'exists': exists})
