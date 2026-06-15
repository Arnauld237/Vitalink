import uuid
from django.db import models
from django.conf import settings


class ConsultationSession(models.Model):
    """Session de téléconsultation."""
    STATUT_CHOICES = [
        ('planifiee', 'Planifiée'),
        ('en_cours', 'En cours'),
        ('terminee', 'Terminée'),
        ('annulee', 'Annulée'),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE,
        related_name='consultations',
    )
    medecin_nom = models.CharField(max_length=200)
    medecin_specialite = models.CharField(max_length=200, blank=True, default='')
    room_name = models.CharField(max_length=200, unique=True)
    statut = models.CharField(max_length=20, choices=STATUT_CHOICES, default='planifiee')
    date_debut = models.DateTimeField(null=True, blank=True)
    date_fin = models.DateTimeField(null=True, blank=True)
    date_planification = models.DateTimeField(auto_now_add=True)
    notes = models.TextField(blank=True, default='')

    class Meta:
        verbose_name = 'Session de téléconsultation'
        verbose_name_plural = 'Sessions de téléconsultation'
        ordering = ['-date_planification']

    def __str__(self):
        return f"{self.medecin_nom} - {self.room_name} ({self.get_statut_display()})"
