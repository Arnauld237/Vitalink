import uuid
from django.db import models


class HealthStructure(models.Model):
    """Structure sanitaire (hôpital, dispensaire, pharmacie)."""
    TYPE_CHOICES = [
        ('hopital', 'Hôpital'),
        ('dispensaire', 'Dispensaire'),
        ('pharmacie', 'Pharmacie'),
        ('clinique', 'Clinique'),
        ('laboratoire', 'Laboratoire'),
    ]

    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    nom = models.CharField(max_length=300)
    type = models.CharField(max_length=20, choices=TYPE_CHOICES)
    adresse = models.TextField()
    latitude = models.FloatField()
    longitude = models.FloatField()
    telephone = models.CharField(max_length=30, blank=True, default='')
    horaires = models.CharField(max_length=200, blank=True, default='')
    services = models.JSONField(default=list, blank=True, help_text="Liste des services proposés")
    est_ouverte = models.BooleanField(default=True)
    photo_url = models.URLField(blank=True, default='')
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'Structure sanitaire'
        verbose_name_plural = 'Structures sanitaires'
        ordering = ['nom']

    def __str__(self):
        return f"{self.nom} ({self.get_type_display()})"
